clear;
clc;

% Leitura do arquivo SSDMT.xlsx como tabela
rede = readtable('SSDMT.xlsx', 'PreserveVariableNames', true);

% Converter colunas relevantes para tipo numérico, se necessário
rede.PN_CON_1 = cellfun(@str2double, rede.PN_CON_1);
rede.PN_CON_2 = cellfun(@str2double, rede.PN_CON_2);

% Solicita a barra da subestação ao usuário (ex.: 642490)
barra_subestacao = input('Digite a barra da subestacao: ');

% Inicializa a tabela ordenada que será preenchida com as linhas mapeadas
matriz_ordenada = table();

% Variáveis auxiliares para controle do mapeamento
num_linhas = height(rede);
linhas_mapeadas = false(num_linhas, 1);   % Marca as linhas já adicionadas
fila_barras = [];                         % Fila de barras a serem varridas
barras_processadas = [];                  % Lista de barras já processadas

% Inicial: a barra da subestação é a que foi informada
barra_atual = barra_subestacao;
fila_barras(end+1) = barra_atual;

% Processamento tipo busca em largura (BFS)
while ~isempty(fila_barras)
    % Retira a primeira barra da fila
    barra_atual = fila_barras(1);
    fila_barras(1) = [];
    
    % Se já foi processada, pula para a próxima iteração
    if ismember(barra_atual, barras_processadas)
        continue;
    end
    barras_processadas(end+1) = barra_atual;
    
    % --- Primeira varredura: procurar barra_atual na primeira coluna (PN_CON_1) ---
    indices_primeira = find(rede.PN_CON_1 == barra_atual);
    for i = 1:length(indices_primeira)
        idx = indices_primeira(i);
        if ~linhas_mapeadas(idx)
            % Adiciona a linha completa na tabela ordenada
            matriz_ordenada = [matriz_ordenada; rede(idx,:)];
            linhas_mapeadas(idx) = true;
            % A nova barra a ser procurada é o valor na segunda coluna (PN_CON_2)
            nova_barra = rede.PN_CON_2(idx);
            if ~ismember(nova_barra, barras_processadas) && ~ismember(nova_barra, fila_barras)
                fila_barras(end+1) = nova_barra;
            end
        end
    end
    
    % --- Segunda varredura: procurar barra_atual na segunda coluna (PN_CON_2) ---
    indices_segunda = find(rede.PN_CON_2 == barra_atual);
    for i = 1:length(indices_segunda)
        idx = indices_segunda(i);
        if ~linhas_mapeadas(idx)
            % Pega a linha e troca a primeira e segunda coluna
            linha_aux = rede(idx, :);
            temp = linha_aux.PN_CON_1;
            linha_aux.PN_CON_1 = linha_aux.PN_CON_2;
            linha_aux.PN_CON_2 = temp;
            
            % Adiciona a linha modificada na matriz ordenada
            matriz_ordenada = [matriz_ordenada; linha_aux];
            linhas_mapeadas(idx) = true;
            % A nova barra a ser procurada é a que agora está na segunda coluna
            nova_barra = linha_aux.PN_CON_2;
            if ~ismember(nova_barra, barras_processadas) && ~ismember(nova_barra, fila_barras)
                fila_barras(end+1) = nova_barra;
            end
        end
    end
end

% Exibe a matriz ordenada no Command Window
disp(matriz_ordenada);

% Salva a matriz ordenada em um novo arquivo Excel
writetable(matriz_ordenada, 'matriz_ordenada.xlsx');


