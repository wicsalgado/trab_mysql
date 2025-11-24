DROP DATABASE IF EXISTS techmarica;
CREATE DATABASE techmarica;
USE techmarica;
CREATE TABLE funcionario (
id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
nome_funcionario VARCHAR(150) NOT NULL,
area_atuacao_funcionario VARCHAR(150) NOT NULL,
situacao_funcionario VARCHAR(20) NOT NULL DEFAULT 'ATIVO',
data_admissao_funcionario DATE NOT NULL
);
CREATE TABLE maquina (
id_maquina INT AUTO_INCREMENT PRIMARY KEY,
nome_modelo_maquina VARCHAR(150) NOT NULL,
localizacao_maquina VARCHAR(150) NOT NULL,
situacao_maquina VARCHAR(50) NOT NULL DEFAULT 'OPERACIONAL'
);
CREATE TABLE produto (
id_produto INT AUTO_INCREMENT PRIMARY KEY,
codigo_interno_produto VARCHAR(50) NOT NULL UNIQUE,
nome_comercial_produto VARCHAR(150) NOT NULL,
id_funcionario_responsavel INT NOT NULL,
custo_producao_estimado DECIMAL(10,2) NOT NULL DEFAULT 0.00,
data_inclusao_catalogo DATE NOT NULL,
FOREIGN KEY (id_funcionario_responsavel)
REFERENCES funcionario(id_funcionario)
);
CREATE TABLE ordem_producao (
id_ordem_producao INT AUTO_INCREMENT PRIMARY KEY,
id_produto INT NOT NULL,
id_maquina INT NOT NULL,
id_funcionario_autorizador INT NOT NULL,
data_inicio DATE NOT NULL,
data_conclusao DATE DEFAULT NULL,
quantidade_itens INT NOT NULL DEFAULT 1,
situacao_ordem VARCHAR(50) NOT NULL DEFAULT 'EM PRODUCAO',
FOREIGN KEY (id_produto) REFERENCES produto(id_produto),
FOREIGN KEY (id_maquina) REFERENCES maquina(id_maquina),
FOREIGN KEY (id_funcionario_autorizador) REFERENCES funcionario(id_funcionario)
);
INSERT INTO funcionario (
nome_funcionario,
area_atuacao_funcionario,
situacao_funcionario,
data_admissao_funcionario
) VALUES
('Mariana Alves', 'Engenharia de Producao', 'ATIVO', '2019-03-15'),
('Rafael Costa', 'Controle de Qualidade', 'ATIVO', '2020-07-01'),
('Beatriz Silva', 'Manutencao de Maquinas', 'ATIVO', '2018-11-20'),
('Lucas Ferreira', 'Logistica', 'INATIVO', '2016-01-10'),
('Ana Pereira', 'Pesquisa e Desenvolvimento', 'ATIVO', '2021-06-30');
INSERT INTO maquina (
nome_modelo_maquina,
localizacao_maquina,
situacao_maquina
) VALUES
('Linha A3 Cortadora de Circuito', 'Pavilhao 1 Setor A', 'OPERACIONAL'),
('Montadora M5', 'Pavilhao 2 Setor B', 'OPERACIONAL'),
('Forno de Reflow F2', 'Pavilhao 1 Setor C', 'EM MANUTENCAO');
INSERT INTO produto (
codigo_interno_produto,
nome_comercial_produto,
id_funcionario_responsavel,
custo_producao_estimado,
data_inclusao_catalogo
) VALUES
('TM001', 'Sensor Alpha', 1, 12.50, '2022-02-10'),
('TM002', 'Placa Beta', 2, 25.75, '2021-08-05'),
('TM003', 'Modulo Gama', 5, 45.00, '2023-01-20'),
('TM004', 'Sensor Sigma', 1, 15.00, '2020-05-12'),
('TM005', 'Placa Delta', 2, 30.40, '2019-09-30');
INSERT INTO ordem_producao (
id_produto,
id_maquina,
id_funcionario_autorizador,
data_inicio,
data_conclusao,
quantidade_itens,
situacao_ordem
) VALUES
(1, 1, 2, '2024-10-01', '2024-10-03', 100, 'FINALIZADA'),
(2, 2, 1, '2025-03-15', NULL, 250, 'EM PRODUCAO'),
(3, 2, 5, '2025-04-01', NULL, 50, 'EM PRODUCAO'),
(4, 1, 3, '2024-12-05', '2024-12-06', 180, 'FINALIZADA'),
(5, 3, 2, '2025-02-20', '2025-02-25', 75, 'FINALIZADA');
SELECT
id_ordem_producao,
id_produto,
id_maquina,
id_funcionario_autorizador,
data_inicio,
data_conclusao,
quantidade_itens,
situacao_ordem
FROM
ordem_producao;
SELECT
ordem_producao.id_ordem_producao,
produto.codigo_interno_produto,
produto.nome_comercial_produto,
maquina.nome_modelo_maquina,
funcionario_autorizador.nome_funcionario AS nome_funcionario_autorizador,
funcionario_responsavel.nome_funcionario AS nome_funcionario_responsavel,
ordem_producao.data_inicio,
ordem_producao.data_conclusao,
ordem_producao.quantidade_itens,
ordem_producao.situacao_ordem
FROM
ordem_producao
INNER JOIN produto
ON ordem_producao.id_produto = produto.id_produto
INNER JOIN maquina
ON ordem_producao.id_maquina = maquina.id_maquina
INNER JOIN funcionario AS funcionario_autorizador
ON ordem_producao.id_funcionario_autorizador = funcionario_autorizador.id_funcionario
INNER JOIN funcionario AS funcionario_responsavel
ON produto.id_funcionario_responsavel = funcionario_responsavel.id_funcionario;

SELECT
id_funcionario,
nome_funcionario,
area_atuacao_funcionario,
situacao_funcionario
FROM
funcionario
WHERE
situacao_funcionario = 'INATIVO';
SELECT
funcionario.nome_funcionario AS nome_funcionario_responsavel,
COUNT(produto.id_produto) AS quantidade_produtos
FROM
funcionario
LEFT JOIN produto
ON funcionario.id_funcionario = produto.id_funcionario_responsavel
GROUP BY
funcionario.id_funcionario,
funcionario.nome_funcionario;

SELECT
id_produto,
codigo_interno_produto,
nome_comercial_produto
FROM
produto
WHERE
nome_comercial_produto LIKE 'S%';
SELECT
id_produto,
nome_comercial_produto,
data_inclusao_catalogo,
TIMESTAMPDIFF(
        YEAR,
        data_inclusao_catalogo,
        CURRENT_DATE
) AS idade_produto_anos
FROM
produto;
SELECT
maquina.id_maquina,
maquina.nome_modelo_maquina,
COUNT(ordem_producao.id_ordem_producao) AS quantidade_ordens,
SUM(ordem_producao.quantidade_itens) AS quantidade_total_itens
FROM
maquina
LEFT JOIN ordem_producao
ON maquina.id_maquina = ordem_producao.id_maquina
GROUP BY
maquina.id_maquina,
maquina.nome_modelo_maquina;

CREATE VIEW visao_producao AS
SELECT
ordem_producao.id_ordem_producao,
produto.codigo_interno_produto,
produto.nome_comercial_produto,
maquina.nome_modelo_maquina,
funcionario_autorizador.nome_funcionario AS nome_funcionario_autorizador,
funcionario_responsavel.nome_funcionario AS nome_funcionario_responsavel,
ordem_producao.data_inicio,
ordem_producao.data_conclusao,
ordem_producao.quantidade_itens,
ordem_producao.situacao_ordem
FROM
ordem_producao
INNER JOIN produto
ON ordem_producao.id_produto = produto.id_produto
INNER JOIN maquina
ON ordem_producao.id_maquina = maquina.id_maquina
INNER JOIN funcionario AS funcionario_autorizador
ON ordem_producao.id_funcionario_autorizador = funcionario_autorizador.id_funcionario
INNER JOIN funcionario AS funcionario_responsavel
ON produto.id_funcionario_responsavel = funcionario_responsavel.id_funcionario;

SELECT * FROM visao_producao;
DELIMITER //
CREATE PROCEDURE registrar_ordem_producao (
IN parametro_id_produto INT,
IN parametro_id_funcionario_autorizador INT,
IN parametro_id_maquina INT
)
BEGIN
INSERT INTO ordem_producao (
        id_produto,
        id_maquina,
        id_funcionario_autorizador,
        data_inicio,
        data_conclusao,
        quantidade_itens,
        situacao_ordem
) VALUES (
        parametro_id_produto,
        parametro_id_maquina,
        parametro_id_funcionario_autorizador,
        CURRENT_DATE,
        NULL,
        1,
        'EM PRODUCAO'
);

SELECT CONCAT(
        'Ordem de producao criada com sucesso. Id da nova ordem: ',
        LAST_INSERT_ID()
) AS mensagem_confirmacao;
END;
//
DELIMITER ;
CALL registrar_ordem_producao(1, 2, 1);
DELIMITER //
CREATE TRIGGER atualizar_situacao_ordem_para_finalizada
BEFORE UPDATE ON ordem_producao
FOR EACH ROW
BEGIN
IF OLD.data_conclusao IS NULL
	AND NEW.data_conclusao IS NOT NULL THEN
	SET NEW.situacao_ordem = 'FINALIZADA';
END IF;
END;
//
DELIMITER ;
UPDATE
ordem_producao
SET
data_conclusao = '2025-05-10'
WHERE
id_ordem_producao = 2;
SELECT * FROM ordem_producao WHERE id_ordem_producao = 2;