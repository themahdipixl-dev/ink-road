# Stage 3: road building
- `core/road.gd`: thick black line; cost = length x `road_cost_per_unit`.
- Drag node to node with line and cost preview.
- Validate: no duplicate, enough budget, minimum length.
- Long press removes a road (50% refund).
- `core/map_graph.gd` holds nodes and edges.
- Signals `road_built`, `road_removed`, `budget_changed`.

Accept: roads build without errors, budget drops and is never exceeded.
