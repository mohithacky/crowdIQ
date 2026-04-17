import numpy as np
import matplotlib.pyplot as plt
import time

# --- Configuration & Parameters ---
GRID_SIZE = 50.0
NUM_PEOPLE = 250
STEPS = 250
STEP_SIZE = 0.8
REACHED_THRESHOLD = 1.5
DENSITY_BINS = 25  # Divide the 50x50 grid into 25x25 bins
CONGESTION_THRESHOLD = 10  # Density above this triggers a congestion alert

# Target locations within the stadium
TARGETS = {
    'Entry Gate': np.array([5.0, 5.0]),
    'Food Stall': np.array([25.0, 40.0]),
    'Exit': np.array([45.0, 10.0])
}
TARGET_NAMES = list(TARGETS.keys())
TARGET_COORDS = np.array(list(TARGETS.values()))

def init_people(num_people, grid_size):
    """
    Initialize crowd agents with random positions and assigned targets.
    """
    # Random x, y positions between 0 and grid_size
    positions = np.random.rand(num_people, 2) * grid_size
    # Randomly assign a target (by index) to each person
    target_indices = np.random.randint(0, len(TARGET_NAMES), size=num_people)
    return positions, target_indices

def move_people(positions, target_indices, step_size):
    """
    Update positions by moving people smoothly towards their target destination.
    Normalizes direction vectors to maintain constant movement speed.
    """
    # Fetch coordinates of the current target for each person
    current_targets = TARGET_COORDS[target_indices]
    
    # Calculate direction vectors from current positions to targets
    directions = current_targets - positions
    
    # Calculate Euclidean distance to targets
    distances = np.linalg.norm(directions, axis=1, keepdims=True)
    
    # Prevent division by zero if someone is exactly at their target
    safe_distances = distances.copy()
    safe_distances[safe_distances == 0] = 1.0
    
    # Normalize directions to create unit vectors
    normalized_directions = directions / safe_distances
    
    # Stop moving if distance is smaller than step size to prevent jittering past the target
    move_steps = np.minimum(step_size, distances)
    
    # Update positions
    new_positions = positions + normalized_directions * move_steps
    
    # Keep people within the grid boundaries (just in case)
    new_positions = np.clip(new_positions, 0, GRID_SIZE)
    
    return new_positions, distances.flatten()

def assign_new_targets(target_indices, distances, threshold):
    """
    Check if anyone reached their target and assign them a new random one.
    """
    # Find agents who are close enough to their target
    reached = distances < threshold
    num_reached = np.sum(reached)
    
    if num_reached > 0:
        # Assign new random targets to those who reached their destination
        new_targets = np.random.randint(0, len(TARGET_NAMES), size=num_reached)
        target_indices[reached] = new_targets
    
    return target_indices

def calculate_density(positions, grid_size, bins):
    """
    Compute 2D histogram of crowd positions to generate a density heatmap.
    """
    # Define bin edges covering the entire grid
    x_edges = np.linspace(0, grid_size, bins + 1)
    y_edges = np.linspace(0, grid_size, bins + 1)
    
    # Calculate the 2D histogram
    density, _, _ = np.histogram2d(positions[:, 0], positions[:, 1], bins=[x_edges, y_edges])
    
    # Transpose the density matrix because histogram2d returns (x_bins, y_bins)
    # but matplotlib imshow expects (y_bins, x_bins) to plot correctly
    return density.T

def visualize(fig, ax_scatter, ax_density, positions, density, iteration):
    """
    Update the scatter plot and heatmap in real-time.
    """
    ax_scatter.clear()
    ax_density.clear()
    
    # --- 1. Scatter Plot (Individual Agents) ---
    # Plot people
    ax_scatter.scatter(positions[:, 0], positions[:, 1], c='black', s=12, alpha=0.6, label='People')
    
    # Plot target locations
    colors = ['green', 'orange', 'red']
    for idx, (name, coord) in enumerate(TARGETS.items()):
        ax_scatter.scatter(coord[0], coord[1], c=colors[idx], s=150, marker='*', edgecolors='black')
        ax_scatter.text(coord[0] + 1.5, coord[1] + 1.5, name, fontsize=10, weight='bold', 
                        bbox=dict(facecolor='white', alpha=0.7, edgecolor='none', pad=2))

    ax_scatter.set_xlim(0, GRID_SIZE)
    ax_scatter.set_ylim(0, GRID_SIZE)
    ax_scatter.set_title(f'Crowd Movement (Step {iteration})', fontsize=12)
    ax_scatter.set_aspect('equal')
    ax_scatter.grid(True, linestyle='--', alpha=0.3)
    
    # --- 2. Density Heatmap ---
    # Plot the 2D histogram as an image
    im = ax_density.imshow(density, origin='lower', cmap='turbo', 
                           extent=[0, GRID_SIZE, 0, GRID_SIZE],
                           vmin=0, vmax=CONGESTION_THRESHOLD + 2, interpolation='gaussian')
    
    ax_density.set_title('Real-Time Density Heatmap', fontsize=12)
    ax_density.set_xlim(0, GRID_SIZE)
    ax_density.set_ylim(0, GRID_SIZE)
    ax_density.set_aspect('equal')
    
    # --- 3. Bonus: Congestion Detection ---
    max_density = np.max(density)
    if max_density >= CONGESTION_THRESHOLD:
        # Display visual alert on the heatmap
        ax_density.text(GRID_SIZE/2, GRID_SIZE - 5, 'CONGESTION ALERT!', 
                        color='white', ha='center', weight='bold', fontsize=14,
                        bbox=dict(facecolor='red', alpha=0.8, edgecolor='black', boxstyle='round,pad=0.5'))

    plt.draw()
    plt.pause(0.01)  # Pause to allow the UI to refresh, creating the animation

def main():
    print("--- Crowd Simulation Started ---")
    print(f"Agents: {NUM_PEOPLE}")
    print(f"Targets: {', '.join(TARGET_NAMES)}")
    
    # 1. Initialize State
    positions, target_indices = init_people(NUM_PEOPLE, GRID_SIZE)
    
    # 2. Setup Matplotlib Interactive Mode
    plt.ion()  # Turn on interactive mode
    fig, (ax_scatter, ax_density) = plt.subplots(1, 2, figsize=(14, 6))
    fig.canvas.manager.set_window_title('Stadium Crowd Simulation Engine')
    
    # 3. Main Simulation Loop
    for step in range(1, STEPS + 1):
        # Update agent coordinates
        positions, distances = move_people(positions, target_indices, STEP_SIZE)
        
        # Check an update targets if agents reached destination
        target_indices = assign_new_targets(target_indices, distances, REACHED_THRESHOLD)
        
        # Recalculate spatial density mapping
        density = calculate_density(positions, GRID_SIZE, DENSITY_BINS)
        
        # Terminal Alert for congestion
        max_density = np.max(density)
        if max_density >= CONGESTION_THRESHOLD:
            print(f"[ALERT] Step {step:03d} - Congestion detected! Max density: {max_density:.0f} people/bin.")
            
        # Refresh visual output
        visualize(fig, ax_scatter, ax_density, positions, density, step)
        
    # Keep the final window open
    plt.ioff()
    print("--- Simulation Complete ---")
    plt.show()

if __name__ == "__main__":
    main()
