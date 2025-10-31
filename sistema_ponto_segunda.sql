-- phpMyAdmin SQL Dump
-- version 5.1.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3307
-- Tempo de geração: 31-Out-2025 às 15:29
-- Versão do servidor: 10.4.21-MariaDB
-- versão do PHP: 8.0.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `sistema_ponto`
--
CREATE DATABASE IF NOT EXISTS `sistema_ponto` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `sistema_ponto`;

DELIMITER $$
--
-- Procedimentos
--
DROP PROCEDURE IF EXISTS `calcular_horas_trabalhadas`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `calcular_horas_trabalhadas` (IN `p_id_func` INT)  BEGIN
  SELECT f.nome,
         SUM(TIMESTAMPDIFF(HOUR, r.hora_entrada, r.hora_saida)) AS horas_trabalhadas
  FROM REGISTRO_PONTO r
  JOIN FUNCIONARIO f ON r.id_funcionario = f.id_funcionario
  WHERE f.id_funcionario = p_id_func
  GROUP BY f.nome;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura da tabela `funcionario`
--

DROP TABLE IF EXISTS `funcionario`;
CREATE TABLE `funcionario` (
  `id_funcionario` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `cpf` char(11) NOT NULL,
  `cargo` varchar(50) DEFAULT NULL,
  `setor` varchar(50) DEFAULT NULL,
  `data_admissao` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Extraindo dados da tabela `funcionario`
--

INSERT INTO `funcionario` (`id_funcionario`, `nome`, `cpf`, `cargo`, `setor`, `data_admissao`) VALUES
(4, 'Renata Cardoso', '12345678910', 'Analista de RH', 'Recursos Humanos', '2025-02-25'),
(5, 'Alessandro Cardoso', '12345678911', 'Desenvolvedor', 'TI', '2025-02-25'),
(6, 'Yasmin Rosa', '12345678912', 'Suporte Técnico', 'TI', '2025-02-25');

-- --------------------------------------------------------

--
-- Estrutura da tabela `registro_ponto`
--

DROP TABLE IF EXISTS `registro_ponto`;
CREATE TABLE `registro_ponto` (
  `id_ponto` int(11) NOT NULL,
  `data_ponto` date NOT NULL,
  `hora_entrada` time DEFAULT NULL,
  `hora_saida` time DEFAULT NULL,
  `hora_intervalo` time DEFAULT NULL,
  `id_funcionario` int(11) NOT NULL
) ;

--
-- Acionadores `registro_ponto`
--
DROP TRIGGER IF EXISTS `nao_pode_registro_duplicado`;
DELIMITER $$
CREATE TRIGGER `nao_pode_registro_duplicado` BEFORE INSERT ON `registro_ponto` FOR EACH ROW BEGIN
  IF EXISTS (
    SELECT 1 FROM REGISTRO_PONTO
    WHERE id_funcionario = NEW.id_funcionario
      AND data_ponto = NEW.data_ponto
  ) THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Funcionário já possui ponto registrado neste dia.';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura da tabela `usuario`
--

DROP TABLE IF EXISTS `usuario`;
CREATE TABLE `usuario` (
  `id_usuario` int(11) NOT NULL,
  `login` varchar(50) NOT NULL,
  `senha` varchar(255) NOT NULL,
  `tipo_usuario` enum('admin','funcionario') DEFAULT 'funcionario',
  `id_funcionario` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Índices para tabelas despejadas
--

--
-- Índices para tabela `funcionario`
--
ALTER TABLE `funcionario`
  ADD PRIMARY KEY (`id_funcionario`),
  ADD UNIQUE KEY `cpf` (`cpf`);

--
-- Índices para tabela `registro_ponto`
--
ALTER TABLE `registro_ponto`
  ADD PRIMARY KEY (`id_ponto`),
  ADD KEY `id_funcionario` (`id_funcionario`);

--
-- Índices para tabela `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `login` (`login`),
  ADD KEY `id_funcionario` (`id_funcionario`);

--
-- AUTO_INCREMENT de tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `funcionario`
--
ALTER TABLE `funcionario`
  MODIFY `id_funcionario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de tabela `registro_ponto`
--
ALTER TABLE `registro_ponto`
  MODIFY `id_ponto` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `usuario`
--
ALTER TABLE `usuario`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Restrições para despejos de tabelas
--

--
-- Limitadores para a tabela `registro_ponto`
--
ALTER TABLE `registro_ponto`
  ADD CONSTRAINT `registro_ponto_ibfk_1` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionario` (`id_funcionario`) ON UPDATE CASCADE;

--
-- Limitadores para a tabela `usuario`
--
ALTER TABLE `usuario`
  ADD CONSTRAINT `usuario_ibfk_1` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionario` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
