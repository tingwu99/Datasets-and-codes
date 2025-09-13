clc;clear;close all;


data1 = xlsread('incomplete_data.xlsx'); 
data1 = data1(1:25,1:48);  

n = size(data1, 1);      
E = cell(n,1);           
m = 6;                   
k= 8;                   

W_c = [0.12 0.14 0.1 0.12 0.13 0.13 0.15 0.11]; 


bata = 0.4;  
eta = 0.5;    
efselo = 0.65; 
derta = 0.91;  


miss = zeros(n,1);  
Se = miss;          
Sm = zeros(n,n);    

for i = 1:n
    for j = 1:k
        E{i}(:, j)=data1(i, m*(j-1)+1:m*j);
    end
end

for i = 1:n      
    for j = 1:k  
        E{i}(:,j) = (E{i}(:,j)-min(E{i}(:,j))) / ( max(E{i}(:,j)) - min(E{i}(:,j)));  
    end
end


for i = 1:n
    if all(~isnan(E{i})) 
        miss(i) = 0;
    else
        miss(i) = sum( isnan(E{i}(:)) );
    end
end

data2 = xlsread('overt_trust.xlsx');
OT= data2(1:25, 1:25); 
for i = 1:n
    OT(i,i) = 0;
end


common_friends = zeros(n);   
F = zeros(n,1);          
for i = 1:n
    OT(i,i) = 0;          
    F(i) = sum(OT(i,:));
    for j = 1:n
        if i ~= j           
            common_friends(i, j) = sum(OT(i,:) & OT(j,:)); 
        end
    end
end

LT= zeros(n);    
for i = 1:n
    for j = 1:n
        if i ~= j
            LT(i, j) =common_friends(i,j)/F(i) ;
        end
    end
end


adjacencyMatrix=zeros(n);
for i=1:n
    for j=1:n
        if i ~= j
            adjacencyMatrix(i,j)=efselo*OT(i,j)+(1-efselo)*LT(i,j);
        end
    end
end

for i=1:n
    for j=1:n
        if adjacencyMatrix(i,j)==0 && i ~= j
            adjacencyMatrix(i,j)=NaN;
        end
    end
end

allPaths = cell(n);
for i = 1:n
    for j = 1:n
        if i ~= j && isnan(adjacencyMatrix(i,j))  
            allPaths{i,j} = find_Paths(adjacencyMatrix, i, j); 

        end
    end
end


t_mod = @(a, b) (a .* b )/(1 + (1 - a) .* (1 - b));


pathTrustValues = cell(n);
maxTrustMatrix = zeros(n); 
minExpertMatrix = inf(n); 
for i = 1:n
    for j = 1:n
        if ~isempty(allPaths{i,j})
            trust_values = zeros(1, length(allPaths{i,j}));
            for p = 1:length(allPaths{i,j})
                path = allPaths{i,j}{p};
                trust = 1; 
                for i1 = 1:length(path)-1
                    trust = t_mod(trust, adjacencyMatrix(path(i1), path(i1+1)));
                end
                trust_values(p) = trust;
                maxTrustMatrix(i,j) = max(maxTrustMatrix(i,j), trust); 
                expert_count = length(unique(path));
                minExpertMatrix(i,j) = min(minExpertMatrix(i,j), expert_count); 
            end
            pathTrustValues{i,j} = trust_values;
        end
    end
end


pathWeights = cell(n);
for i = 1:n
    for j = 1:n
        if ~isempty(allPaths{i,j})
            weights = zeros(1, length(allPaths{i,j}));
            for p = 1:length(allPaths{i,j})
                path = allPaths{i,j}{p};
 
                trust_weight = pathTrustValues{i,j}(p) / maxTrustMatrix(i,j);
  
                expert_count = length(unique(path)); 
                expert_weight = minExpertMatrix(i,j) / expert_count;

                weights(p) = 0.5 * trust_weight + 0.5 * expert_weight;
            end
            pathWeights{i,j} = weights;
        end
    end
end


for i = 1:n
    for j = 1:n
        if ~isempty(allPaths{i,j})
            
            totalWeight = sum(pathWeights{i,j});
            normalizedWeights = pathWeights{i,j} / totalWeight;
            
            aggregatedTrust = sum(normalizedWeights .* pathTrustValues{i,j});
            
            adjacencyMatrix(i,j) = aggregatedTrust;
        end
    end
end

Tr = adjacencyMatrix; 

E1 = fill_Missing(E, Tr);

