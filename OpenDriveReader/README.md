# OpenDriveReader

A MATLAB class for reading ASAM OpenDRIVE (.xodr) files, extracting road geometries and connections, and performing basic queries such as finding the road ID for a given position and computing routes through complex road networks with junctions.

## Features
- **Parse OpenDRIVE files**: Reads road geometries and connections (including junctions).
- **Position Query**: Returns the road ID for a given (x, y) position.
- **Route Finding**: Computes a route (sequence of road IDs) between two roads, supporting complex junctions.

## Requirements
- MATLAB R2016b or newer (for `xmlread`, `containers.Map`, and classdef syntax)
- An ASAM OpenDRIVE file (typically `.xodr` XML format)

## Usage

1. **Add the class to your MATLAB path:**
   ```matlab
   addpath('OpenDriveReader');
   ```

2. **Create an instance and load an OpenDRIVE file:**
   ```matlab
   reader = OpenDriveReader('yourfile.xodr');
   ```

3. **Get the road ID for a position:**
   ```matlab
   x = 100;
   y = 200;
   roadId = reader.getRoadId(x, y);
   disp(['Road ID: ', roadId]);
   ```

4. **Find a route between two roads:**
   ```matlab
   startRoadId = '1';
   endRoadId = '5';
   route = reader.findRoute(startRoadId, endRoadId);
   disp(['Route: ', strjoin(route, ' -> ')]);
   ```

## Notes
- The class currently uses the reference line (centerline) of each road for position queries.
- For more accurate or lane-level queries, further extension is needed.
- The route-finding algorithm uses breadth-first search (BFS) and supports complex junctions.

## License
MIT License (or specify your own)