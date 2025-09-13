function paths = find_Paths(adjMatrix, startNode, endNode)

    visited = false(1, size(adjMatrix, 1));
    paths = dfs(adjMatrix, startNode, endNode, visited, [], {}, 1);

end
