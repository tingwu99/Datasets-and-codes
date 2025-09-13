function paths = dfs(adjMatrix, currentNode, endNode, visited, currentPath, paths, currentLength)


    if currentLength > 4
        return;  
    end

    visited(currentNode) = true;  
    currentPath = [currentPath, currentNode];
    
    if currentNode == endNode
        paths{end+1} = currentPath;
    else
        neighbors = find(~isnan(adjMatrix(currentNode, :)));
        for i = 1:length(neighbors)
            if ~visited(neighbors(i))
                paths = dfs(adjMatrix, neighbors(i), endNode, visited, currentPath, paths, currentLength + 1);
                
            end
        end
    end
    
    visited(currentNode) = false;
end
