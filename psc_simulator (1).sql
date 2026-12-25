-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- 主機： 127.0.0.1
-- 產生時間： 2026-12-24 16:10:36
-- 伺服器版本： 10.11.20-MariaDB
-- PHP 版本： 8.6.1

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- 資料庫： `psc_simulator`
--

-- --------------------------------------------------------

--
-- 資料表結構 `deficiency_types`
--

CREATE TABLE `deficiency_types` (
  `id` int(11) NOT NULL,
  `category_zh` varchar(100) NOT NULL,
  `category_en` varchar(100) NOT NULL,
  `deficiency_count` int(11) NOT NULL,
  `weight_score` decimal(5,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `deficiency_types`
--

INSERT INTO `deficiency_types` (`id`, `category_zh`, `category_en`, `deficiency_count`, `weight_score`) VALUES
(1, '航行安全', 'Safety of Navigation', 783, 12.00),
(2, '防火安全', 'Fire Safety', 647, 25.00),
(3, '證書', 'Certificate & Documentation', 486, 22.00),
(4, '救生裝備', 'Life Saving Appliances', 409, 26.00),
(5, '工作環境及生活條件', 'Working and Living Conditions', 405, 8.00),
(6, '水、風雨密', 'Water/Weather Tight Conditions', 378, 18.00),
(7, '緊急應變系統', 'Emergency Systems', 213, 24.00),
(8, '污染防護', 'Pollution Prevention', 195, 20.00),
(9, '無線電通訊', 'Radio Communications', 157, 14.00),
(10, '結構', 'Structural Conditions', 147, 28.00),
(11, '推進主機與輔機', 'Propulsion and Auxiliary Machinery', 101, 20.00),
(12, '警報系統', 'Alarms', 84, 10.00),
(13, '勞動條件', 'Labour Conditions', 71, 8.00),
(14, 'ISM 國際船舶安全管理', 'ISM', 66, 15.00),
(15, '貨物操作及裝備', 'Cargo Operations Including Equipment', 36, 12.00),
(16, 'ISPS 國際船舶保全管理', 'ISPS', 31, 15.00),
(17, '危險貨物', 'Dangerous goods', 5, 30.00),
(18, '其他', 'Other', 330, 5.00);

-- --------------------------------------------------------

--
-- 資料表結構 `monthly_stats`
--

CREATE TABLE `monthly_stats` (
  `id` int(11) NOT NULL,
  `year_month` varchar(10) NOT NULL,
  `checked_count` int(11) NOT NULL,
  `deficiency_count` int(11) NOT NULL,
  `detained_count` int(11) NOT NULL,
  `deficiency_rate` decimal(5,4) NOT NULL,
  `detention_rate` decimal(5,4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `monthly_stats`
--

INSERT INTO `monthly_stats` (`id`, `year_month`, `checked_count`, `deficiency_count`, `detained_count`, `deficiency_rate`, `detention_rate`) VALUES
(1, '2025-01', 60, 36, 11, 0.6000, 0.1833),
(2, '2025-02', 78, 42, 20, 0.5385, 0.2564),
(3, '2025-03', 77, 54, 17, 0.7013, 0.2208),
(4, '2025-04', 73, 49, 21, 0.6712, 0.2877),
(5, '2025-05', 70, 42, 10, 0.6000, 0.1429),
(6, '2025-06', 63, 40, 11, 0.6349, 0.1746),
(7, '2025-07', 77, 44, 8, 0.5714, 0.1039),
(8, '2025-08', 56, 41, 7, 0.7321, 0.1250),
(9, '2025-09', 75, 47, 7, 0.6267, 0.0933),
(10, '2025-10', 66, 40, 13, 0.6061, 0.1970),
(11, '2026-01', 66, 47, 7, 0.7121, 0.1061),
(12, '2026-02', 54, 31, 4, 0.5741, 0.0741),
(13, '2026-03', 74, 38, 5, 0.5135, 0.0676),
(14, '2026-04', 63, 34, 5, 0.5397, 0.0794),
(15, '2026-05', 67, 32, 5, 0.4776, 0.0746),
(16, '2026-06', 69, 32, 4, 0.4638, 0.0580),
(17, '2026-07', 60, 33, 4, 0.5500, 0.0667),
(18, '2026-08', 67, 30, 2, 0.4478, 0.0299),
(19, '2026-09', 88, 32, 4, 0.3636, 0.0455),
(20, '2026-10', 83, 37, 4, 0.4458, 0.0482),
(21, '2026-12', 2, 2, 2, 1.0000, 1.0000);

-- --------------------------------------------------------

--
-- 資料表結構 `ports`
--

CREATE TABLE `ports` (
  `id` int(11) NOT NULL,
  `port_name` varchar(50) NOT NULL,
  `total_arrivals` int(11) NOT NULL,
  `total_inspections` int(11) NOT NULL,
  `total_deficiencies` int(11) NOT NULL,
  `total_detentions` int(11) NOT NULL,
  `detention_rate` decimal(5,2) GENERATED ALWAYS AS (case when `total_inspections` > 0 then `total_detentions` / `total_inspections` * 100 else 0 end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `ports`
--

INSERT INTO `ports` (`id`, `port_name`, `total_arrivals`, `total_inspections`, `total_deficiencies`, `total_detentions`) VALUES
(1, '北部航務中心 (基隆/臺北/蘇澳)', 1231, 197, 91, 41),
(2, '中部航務中心 (臺中)', 2244, 233, 181, 14),
(3, '南部航務中心 (高雄/安平)', 3964, 370, 204, 94),
(4, '東部航務中心 (花蓮)', 173, 67, 55, 6);

-- --------------------------------------------------------

--
-- 資料表結構 `ship_ages`
--

CREATE TABLE `ship_ages` (
  `id` int(11) NOT NULL,
  `age_group` varchar(30) NOT NULL,
  `inspections` int(11) NOT NULL,
  `detentions` int(11) NOT NULL,
  `detention_rate` decimal(5,2) NOT NULL,
  `risk_bonus` decimal(5,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `ship_ages`
--

INSERT INTO `ship_ages` (`id`, `age_group`, `inspections`, `detentions`, `detention_rate`, `risk_bonus`) VALUES
(1, '10年以下', 113, 4, 3.54, 2.00),
(2, '11~15年', 151, 1, 0.66, 0.50),
(3, '16~20年', 183, 5, 2.73, 3.00),
(4, '21年以上', 420, 145, 34.52, 20.00);

-- --------------------------------------------------------

--
-- 資料表結構 `sim_records`
--

CREATE TABLE `sim_records` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `port_id` int(11) NOT NULL,
  `age_id` int(11) NOT NULL,
  `ship_name` varchar(100) NOT NULL,
  `risk_score` decimal(5,2) NOT NULL,
  `action_code` varchar(10) NOT NULL,
  `action_desc` varchar(100) NOT NULL,
  `is_detained` tinyint(1) NOT NULL DEFAULT 0,
  `inspector_note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `sim_records`
--

INSERT INTO `sim_records` (`id`, `user_id`, `port_id`, `age_id`, `ship_name`, `risk_score`, `action_code`, `action_desc`, `is_detained`, `inspector_note`, `created_at`) VALUES
(1, 1, 1, 1, 'TEST01', 22.49, '15', '於下一港口改正', 0, '', '2026-12-24 13:53:03'),
(2, 1, 1, 1, '姬芭', 100.00, '30', '導致留置 (通知 VTS、船旗國及 RO)', 1, '操蛋船隻', '2026-12-24 13:54:58'),
(4, 3, 4, 1, '操', 37.38, '16', '14 天內改正', 0, '啥船', '2026-12-24 14:41:39'),
(5, 3, 1, 4, '22222', 44.49, '16', '14 天內改正', 0, '', '2026-12-24 14:50:27'),
(6, 1, 2, 4, 'nima', 82.61, '30', '導致留置 (通知 VTS、船旗國及 RO)', 1, '', '2026-12-24 15:05:22');

-- --------------------------------------------------------

--
-- 資料表結構 `sim_record_deficiencies`
--

CREATE TABLE `sim_record_deficiencies` (
  `record_id` int(11) NOT NULL,
  `deficiency_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `sim_record_deficiencies`
--

INSERT INTO `sim_record_deficiencies` (`record_id`, `deficiency_id`) VALUES
(1, 5),
(2, 1),
(2, 2),
(2, 3),
(2, 4),
(2, 5),
(2, 6),
(2, 18),
(4, 1),
(4, 6),
(5, 1),
(6, 1),
(6, 2),
(6, 3);

-- --------------------------------------------------------

--
-- 資料表結構 `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(20) DEFAULT 'inspector',
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- 傾印資料表的資料 `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `role`, `created_at`) VALUES
(1, 'c113181144', '$2y$12$T2r9.vkr32ZfWP5Tx05JvOPiDoEuPGntw2IvMUcdRZIK.aTinra/i', 'inspector', '2026-12-24 13:48:13'),
(2, 'c12', '$2y$12$RQYlkRrtr4Poapey8wNvNunIQb9WfjHFfsWLBn2pqbkm6wAwQG0w6', 'inspector', '2026-12-24 14:09:45'),
(3, 'ss', '$2y$12$vsWlvtMhT1hqlJLJK/WmKuJd6pPARhx69estu2WI.WWB63lI5bd8a', 'inspector', '2026-12-24 14:11:00'),
(4, 'saasa', '$2y$12$MtsVgcYaItRz8fCkcjp5K.Uu5Yzk5.b3nlUphDqU2mgbR2Cy3/B.m', 'inspector', '2026-12-24 15:08:51');

--
-- 已傾印資料表的索引
--

--
-- 資料表索引 `deficiency_types`
--
ALTER TABLE `deficiency_types`
  ADD PRIMARY KEY (`id`);

--
-- 資料表索引 `monthly_stats`
--
ALTER TABLE `monthly_stats`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `year_month` (`year_month`);

--
-- 資料表索引 `ports`
--
ALTER TABLE `ports`
  ADD PRIMARY KEY (`id`);

--
-- 資料表索引 `ship_ages`
--
ALTER TABLE `ship_ages`
  ADD PRIMARY KEY (`id`);

--
-- 資料表索引 `sim_records`
--
ALTER TABLE `sim_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `port_id` (`port_id`),
  ADD KEY `age_id` (`age_id`);

--
-- 資料表索引 `sim_record_deficiencies`
--
ALTER TABLE `sim_record_deficiencies`
  ADD PRIMARY KEY (`record_id`,`deficiency_id`),
  ADD KEY `deficiency_id` (`deficiency_id`);

--
-- 資料表索引 `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- 在傾印的資料表使用自動遞增(AUTO_INCREMENT)
--

--
-- 使用資料表自動遞增(AUTO_INCREMENT) `deficiency_types`
--
ALTER TABLE `deficiency_types`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- 使用資料表自動遞增(AUTO_INCREMENT) `monthly_stats`
--
ALTER TABLE `monthly_stats`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- 使用資料表自動遞增(AUTO_INCREMENT) `ports`
--
ALTER TABLE `ports`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- 使用資料表自動遞增(AUTO_INCREMENT) `ship_ages`
--
ALTER TABLE `ship_ages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- 使用資料表自動遞增(AUTO_INCREMENT) `sim_records`
--
ALTER TABLE `sim_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- 使用資料表自動遞增(AUTO_INCREMENT) `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- 已傾印資料表的限制式
--

--
-- 資料表的限制式 `sim_records`
--
ALTER TABLE `sim_records`
  ADD CONSTRAINT `sim_records_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sim_records_ibfk_2` FOREIGN KEY (`port_id`) REFERENCES `ports` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sim_records_ibfk_3` FOREIGN KEY (`age_id`) REFERENCES `ship_ages` (`id`) ON DELETE CASCADE;

--
-- 資料表的限制式 `sim_record_deficiencies`
--
ALTER TABLE `sim_record_deficiencies`
  ADD CONSTRAINT `sim_record_deficiencies_ibfk_1` FOREIGN KEY (`record_id`) REFERENCES `sim_records` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sim_record_deficiencies_ibfk_2` FOREIGN KEY (`deficiency_id`) REFERENCES `deficiency_types` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
