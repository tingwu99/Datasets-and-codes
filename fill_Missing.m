function [E1] = fill_Missing(E, TR)


E1 = cell(size(E));
[m, n] = size(E{1});     

VA = zeros(length(E)); 

for k1 = 1: length(E)
    E1{k1} = zeros(size(E{1})); 
    for k2 = 1:length(E)
        if k1 == k2
            VA(k1,k2) = 1;
        else
          
            ind = [];  
            index1 = 1;       
            for i = 1:m
                for j = 1:n
                    if ~isnan(E{k1}(i,j)) && ~isnan(E{k2}(i,j))
                        ind(index1,:) = [E{k1}(i,j) E{k2}(i,j)];
                        index1 = index1 + 1;
                    end
                end
            end
            if isempty(ind) || size(ind,1) == 1
                VA(k1,k2) = -1;
            else
                ind(:,1) = ind(:,1) - (sum(ind(:,1)) ./ size(ind,1));
                ind(:,2) = ind(:,2) - (sum(ind(:,2)) ./ size(ind,1));
                ind1 = ind.^2;   
                VA(k1,k2) = sum(ind(:,1).*ind(:,2)) ./ sqrt(sum(ind1(:,1)) * sum(ind1(:,2)));
            end
        end
    end
end
VT = (VA + 1 + 2*TR) / 4;

for k1 = 1:length(E)
    for i = 1:m
        for j = 1:n
            if ~isnan(E{k1}(i,j))
                E1{k1}(i,j) = E{k1}(i,j);
            else
                ind = [];
                index1 = 1;
                for k2 = 1:length(E)
                    if ~isnan(E{k2}(i,j)) && k2 ~= k1 
                        ind(index1,1) = k2;
                        index1 = index1 + 1;
                    end
                end
                E1{k1}(i,j) = 0;
                for k3 = 1:length(ind)
                    E1{k1}(i,j) = E1{k1}(i,j) + E{ind(k3)}(i,j)*VT(k1, ind(k3));
                end
                E1{k1}(i,j) = E1{k1}(i,j) / sum(VT(k1,ind));
            end
        end
    end
end

for k1 = 1:length(E1)
    if any(isnan( E1{k1}(:) )) 
        [row1, col1] = find(isnan(E1{k1}));
        if ~isempty(row1)
            idx1 = zeros(n);  
            col2 = unique(col1);
            for i = 1:length(col2)
                for j = 1:n
                    if col2(i) ~= j
                        idx2 = [E1{k1}(:,col2(i)) E1{k1}(:,j)];
                        [row2, ~] = find(isnan(idx2));
                        idx2(row2,:) = [];
                        idx2_1 = sum(idx2(:,1))/size(idx2,1);idx2_2 = sum(idx2(:,2))/size(idx2,1);
                        idx2(:,1) = idx2(:,1) - idx2_1;idx2(:,2) = idx2(:,2) - idx2_2;
                        idx1(col2(i),j) = (sum(idx2(:,1).*idx2(:,2))) / (sqrt( sum(idx2(:,1).^2)*sum(idx2(:,2).^2) ));
                        idx1(col2(i),j) = (idx1(col2(i),j) + 1)/2; 
                    end
                end
            end
        end
        for i = 1:length(col1)  
            E1{k1}(row1(i),col1(i)) = 0; 
            for j1 = 1:n
                if ~isnan(E1{k1}(row1(i),j1)) && j1 ~= col1(i)
                    E1{k1}(row1(i),col1(i)) = E1{k1}(row1(i),col1(i)) + E1{k1}(row1(i),j1)*(idx1(col1(i),j1)/sum(idx1(col1(i),:)));
                end
            end
        end
    end
end



end







