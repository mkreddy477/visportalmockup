classdef OpenDriveReader
    properties
        Roads % Struct array with fields: id, points (Nx2 [x y]), connections (cell array of road ids)
        RoadMap % Map from road id to index in Roads array
    end
    
    methods
        function obj = OpenDriveReader(filename)
            % Constructor: Parse the OpenDRIVE file
            xml = xmlread(filename);
            roadNodes = xml.getElementsByTagName('road');
            nRoads = roadNodes.getLength;
            roads = struct('id', {}, 'points', {}, 'connections', {});
            roadMap = containers.Map();
            % First pass: parse roads and their direct links
            for i = 0:nRoads-1
                roadNode = roadNodes.item(i);
                id = char(roadNode.getAttribute('id'));
                planView = roadNode.getElementsByTagName('planView').item(0);
                geometryNodes = planView.getElementsByTagName('geometry');
                points = [];
                for j = 0:geometryNodes.getLength-1
                    geomNode = geometryNodes.item(j);
                    x = str2double(geomNode.getAttribute('x'));
                    y = str2double(geomNode.getAttribute('y'));
                    points = [points; x, y];
                end
                % Parse direct links (predecessor/successor)
                linkNode = roadNode.getElementsByTagName('link').item(0);
                connections = {};
                if ~isempty(linkNode)
                    predNode = linkNode.getElementsByTagName('predecessor');
                    for k = 0:predNode.getLength-1
                        predId = char(predNode.item(k).getAttribute('elementId'));
                        if ~isempty(predId)
                            connections{end+1} = predId;
                        end
                    end
                    succNode = linkNode.getElementsByTagName('successor');
                    for k = 0:succNode.getLength-1
                        succId = char(succNode.item(k).getAttribute('elementId'));
                        if ~isempty(succId)
                            connections{end+1} = succId;
                        end
                    end
                end
                roads(end+1).id = id;
                roads(end).points = points;
                roads(end).connections = connections;
                roadMap(id) = length(roads);
            end
            % Second pass: parse junctions and add connections
            junctionNodes = xml.getElementsByTagName('junction');
            nJunctions = junctionNodes.getLength;
            for i = 0:nJunctions-1
                junctionNode = junctionNodes.item(i);
                connectionNodes = junctionNode.getElementsByTagName('connection');
                for j = 0:connectionNodes.getLength-1
                    connNode = connectionNodes.item(j);
                    incoming = char(connNode.getAttribute('incomingRoad'));
                    connecting = char(connNode.getAttribute('connectingRoad'));
                    if isKey(roadMap, incoming) && isKey(roadMap, connecting)
                        idx = roadMap(incoming);
                        % Add connecting road as a possible connection from incoming road
                        if ~ismember(connecting, roads(idx).connections)
                            roads(idx).connections{end+1} = connecting;
                        end
                    end
                end
            end
            obj.Roads = roads;
            obj.RoadMap = roadMap;
        end
        
        function roadId = getRoadId(obj, x, y)
            % Returns the road ID for the given (x, y) position
            minDist = inf;
            roadId = '';
            for i = 1:length(obj.Roads)
                pts = obj.Roads(i).points;
                dists = sqrt((pts(:,1) - x).^2 + (pts(:,2) - y).^2);
                [d, ~] = min(dists);
                if d < minDist
                    minDist = d;
                    roadId = obj.Roads(i).id;
                end
            end
        end

        function route = findRoute(obj, startRoadId, endRoadId)
            % Finds a route (sequence of road IDs) from startRoadId to endRoadId
            % Uses BFS for shortest path
            if ~isKey(obj.RoadMap, startRoadId) || ~isKey(obj.RoadMap, endRoadId)
                route = {};
                return;
            end
            visited = containers.Map();
            queue = {{startRoadId}};
            route = {};
            while ~isempty(queue)
                path = queue{1};
                queue(1) = [];
                current = path{end};
                if strcmp(current, endRoadId)
                    route = path;
                    return;
                end
                if isKey(visited, current)
                    continue;
                end
                visited(current) = true;
                idx = obj.RoadMap(current);
                neighbors = obj.Roads(idx).connections;
                for i = 1:length(neighbors)
                    neighbor = neighbors{i};
                    if ~isKey(visited, neighbor) && isKey(obj.RoadMap, neighbor)
                        queue{end+1} = [path, {neighbor}];
                    end
                end
            end
            % If no route found, return empty
        end
    end
end