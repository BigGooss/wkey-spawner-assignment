# wkey-spawner-assignment
[Link to the place](https://www.roblox.com/games/75840858151840/WKAsiRepliCharacters)


This is take-home assignment for WKeystudio. The main goal was to build a spawner for 20+ moving entities while keeping the Recv as low as possible. 

Instead of writing a standard solution, I focused on bypassing default Roblox replication.

## The Approach

The system relies on a server-authoritative architecture with a custom sync pipeline:

*   **The "Camera Hack":** Server-side dummy models are parented to a `Camera` instance in the Workspace. This allows the server to handle physics, collisions, and pathfinding natively using `Humanoid:MoveTo()`, and hides these entities from the automatic replication. As a result: free physics, zero default network traffic.
*   **Buffer Packing:** To sync entity positions to the clients, I packed the data into binary buffers instead of sending tables or instances. 
*   **Unreliable Events:** The buffer is broadcasted via an `UnreliableRemoteEvent`. Dropping a packet here and there is fine for coordinate updates, and it prevents pipeline congestion.

## Iteration Process

This wasn't built in a single straight line. I spent around 8 hours iterating on the problem:
1.  **First iteration:** Testing standard remote events to get a baseline and see the network limits. Basic architecture implementation of systems for firther use.
2.  **Second iteration:** Integrating the Buffer module. This took time but dropped Recv to liss than 3 KB/S.
3.  **Third iteration:** Connecting the pathfinding loop, making spawn controls and finalizing assignment secondary requirements.

## Technical Debt & What I Would Change

Since I prioritized the networking research and optimization, the codebase itself is pretty raw and was mostly written during a late-night session. If I were preparing this for a production environment, here is what I would refactor first:

*   **Client-Side Humanoids:** The client visuals currently still rely on `Humanoid` objects. This is terrible for client CPU performance. In production, these should be stripped down to basic Models/Parts and moved entirely via CFrame Lerping or AnimationControllers.
*   **Code Style:** The code is functional. It needs a cleanup, however, a transition from procedural logic to proper State Machines for entity behaviors. 
*   **Leftover Boilerplate:** Used some AI assistance for boilerplate generation late at night, and there are still a few "refactor this" comments and rough edges left behind.

Overall, the code style isn't my cleanest work, but the networking pipeline demonstrates that its possible to bypass Roblox's default replication limits
