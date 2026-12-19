-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Дек 19 2026 г., 20:50
-- Версия сервера: 10.11.16-MariaDB
-- Версия PHP: 8.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `pm11_v01`
--

DELIMITER $$
--
-- Процедуры
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `place_order` (IN `p_customer_id` BIGINT, IN `p_item_id_1` BIGINT, IN `p_quantity_1` INT, IN `p_item_id_2` BIGINT, IN `p_quantity_2` INT)   BEGIN
    DECLARE v_order_id BIGINT;
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_available INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantity_1 <= 0 OR p_quantity_2 <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM customer
        WHERE customer_id = p_customer_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer not found';
    END IF;

    INSERT INTO sales_order(customer_id)
    VALUES (p_customer_id);

    SET v_order_id = LAST_INSERT_ID();

    SELECT available
    INTO v_available
    FROM stock_item
    WHERE item_id = p_item_id_1
    FOR UPDATE;

    IF v_available < p_quantity_1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for item 1';
    END IF;

    SELECT price INTO v_price
    FROM product p
    JOIN stock_item si ON si.product_id = p.product_id
    WHERE si.item_id = p_item_id_1;

    INSERT INTO order_line(order_id, item_id, quantity, unit_price)
    VALUES (v_order_id, p_item_id_1, p_quantity_1, v_price);

    UPDATE stock_item
    SET available = available - p_quantity_1
    WHERE item_id = p_item_id_1;

    SELECT available
    INTO v_available
    FROM stock_item
    WHERE item_id = p_item_id_2
    FOR UPDATE;

    IF v_available < p_quantity_2 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for item 2';
    END IF;

    SELECT price INTO v_price
    FROM product p
    JOIN stock_item si ON si.product_id = p.product_id
    WHERE si.item_id = p_item_id_2;

    INSERT INTO order_line(order_id, item_id, quantity, unit_price)
    VALUES (v_order_id, p_item_id_2, p_quantity_2, v_price);

    UPDATE stock_item
    SET available = available - p_quantity_2
    WHERE item_id = p_item_id_2;

    COMMIT;

    SELECT v_order_id AS created_order_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `app_role`
--

CREATE TABLE `app_role` (
  `role_id` bigint(20) NOT NULL,
  `name` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `app_role`
--

INSERT INTO `app_role` (`role_id`, `name`) VALUES
(1, 'Клиент');

-- --------------------------------------------------------

--
-- Структура таблицы `category`
--

CREATE TABLE `category` (
  `category_id` bigint(20) NOT NULL,
  `name` varchar(120) NOT NULL
) ;

--
-- Дамп данных таблицы `category`
--

INSERT INTO `category` (`category_id`, `name`) VALUES
(1, 'Обувь');

-- --------------------------------------------------------

--
-- Структура таблицы `customer`
--

CREATE TABLE `customer` (
  `customer_id` bigint(20) NOT NULL,
  `login` varchar(80) NOT NULL,
  `last_name` varchar(80) NOT NULL,
  `first_name` varchar(80) NOT NULL,
  `patronymic` varchar(80) NOT NULL DEFAULT '',
  `role_id` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `customer`
--

INSERT INTO `customer` (`customer_id`, `login`, `last_name`, `first_name`, `patronymic`, `role_id`) VALUES
(1, 'client', 'Иванов', 'Иван', 'Иванович', 1),
(2, 'buyer', 'Петрова', 'Анна', 'Сергеевна', 1);

-- --------------------------------------------------------

--
-- Структура таблицы `import_orders`
--

CREATE TABLE `import_orders` (
  `order_id` bigint(20) DEFAULT NULL,
  `ordered_at` datetime DEFAULT NULL,
  `full_name` varchar(250) DEFAULT NULL,
  `category` varchar(120) DEFAULT NULL,
  `name` varchar(200) DEFAULT NULL,
  `manufacturer` varchar(120) DEFAULT NULL,
  `size` varchar(30) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `unit_price` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `import_orders`
--

INSERT INTO `import_orders` (`order_id`, `ordered_at`, `full_name`, `category`, `name`, `manufacturer`, `size`, `quantity`, `unit_price`) VALUES
(1, '2026-09-01 10:00:00', 'Иванов Иван Иванович', 'Обувь', 'Кроссовки для бега', 'Учебная фабрика', '38', 1, 101.00);

-- --------------------------------------------------------

--
-- Структура таблицы `import_products`
--

CREATE TABLE `import_products` (
  `category` varchar(120) DEFAULT NULL,
  `subcategory` varchar(120) DEFAULT NULL,
  `image_path` varchar(255) DEFAULT NULL,
  `name` varchar(200) DEFAULT NULL,
  `manufacturer` varchar(120) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `composition` text DEFAULT NULL,
  `price` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `import_products`
--

INSERT INTO `import_products` (`category`, `subcategory`, `image_path`, `name`, `manufacturer`, `description`, `composition`, `price`) VALUES
('Обувь', 'Основной ассортимент', '', 'Кроссовки для бега', 'Учебная фабрика', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', 101.00),
('Обувь', 'Основной ассортимент', '', 'Кеды для зала', 'Учебная фабрика', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 21.00),
('Обувь', 'Основной ассортимент', '', 'Кроссовки для бега — облегчённая модель', 'Учебная фабрика', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', 10.00),
('Обувь', 'Основной ассортимент', '', 'Кеды для зала — усиленная модель', 'Учебная фабрика', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 221.00),
('Обувь', 'Основной ассортимент', '', 'Кроссовки для бега — резервная модель', 'Учебная фабрика', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 51.00);

-- --------------------------------------------------------

--
-- Структура таблицы `import_sizes`
--

CREATE TABLE `import_sizes` (
  `label` varchar(30) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `import_sizes`
--

INSERT INTO `import_sizes` (`label`) VALUES
('38'),
('39');

-- --------------------------------------------------------

--
-- Структура таблицы `import_stock`
--

CREATE TABLE `import_stock` (
  `name` varchar(200) DEFAULT NULL,
  `manufacturer` varchar(120) DEFAULT NULL,
  `size` varchar(30) DEFAULT NULL,
  `available` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `import_stock`
--

INSERT INTO `import_stock` (`name`, `manufacturer`, `size`, `available`) VALUES
('Кроссовки для бега', 'Учебная фабрика', '38', 5),
('Кроссовки для бега', 'Учебная фабрика', '39', 3),
('Кеды для зала', 'Учебная фабрика', '38', 2),
('Кеды для зала', 'Учебная фабрика', '39', 1),
('Кроссовки для бега — облегчённая модель', 'Учебная фабрика', '38', 2),
('Кроссовки для бега — облегчённая модель', 'Учебная фабрика', '39', 1),
('Кеды для зала — усиленная модель', 'Учебная фабрика', '38', 2),
('Кеды для зала — усиленная модель', 'Учебная фабрика', '39', 1),
('Кроссовки для бега — резервная модель', 'Учебная фабрика', '38', 2),
('Кроссовки для бега — резервная модель', 'Учебная фабрика', '39', 0);

-- --------------------------------------------------------

--
-- Структура таблицы `import_users`
--

CREATE TABLE `import_users` (
  `last_name` varchar(80) DEFAULT NULL,
  `first_name` varchar(80) DEFAULT NULL,
  `patronymic` varchar(80) DEFAULT NULL,
  `login` varchar(80) DEFAULT NULL,
  `role` varchar(80) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `import_users`
--

INSERT INTO `import_users` (`last_name`, `first_name`, `patronymic`, `login`, `role`) VALUES
('Иванов', 'Иван', 'Иванович', 'client', 'Клиент'),
('Петрова', 'Анна', 'Сергеевна', 'buyer', 'Клиент');

-- --------------------------------------------------------

--
-- Структура таблицы `manufacturer`
--

CREATE TABLE `manufacturer` (
  `manufacturer_id` bigint(20) NOT NULL,
  `name` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `manufacturer`
--

INSERT INTO `manufacturer` (`manufacturer_id`, `name`) VALUES
(1, 'Учебная фабрика');

-- --------------------------------------------------------

--
-- Структура таблицы `order_line`
--

CREATE TABLE `order_line` (
  `order_id` bigint(20) NOT NULL,
  `item_id` bigint(20) NOT NULL,
  `quantity` int(11) NOT NULL CHECK (`quantity` > 0),
  `unit_price` decimal(12,2) NOT NULL CHECK (`unit_price` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `order_line`
--

INSERT INTO `order_line` (`order_id`, `item_id`, `quantity`, `unit_price`) VALUES
(1, 1, 1, 101.00),
(2, 1, 1, 101.00),
(2, 2, 1, 101.00),
(3, 3, 1, 21.00),
(4, 3, 1, 21.00),
(4, 4, 1, 21.00),
(7, 1, 1, 101.00),
(7, 2, 1, 101.00);

-- --------------------------------------------------------

--
-- Структура таблицы `product`
--

CREATE TABLE `product` (
  `product_id` bigint(20) NOT NULL,
  `subcategory_id` bigint(20) NOT NULL,
  `manufacturer_id` bigint(20) NOT NULL,
  `name` varchar(200) NOT NULL,
  `image_path` varchar(255) NOT NULL DEFAULT '',
  `description` text NOT NULL,
  `composition` text NOT NULL,
  `price` decimal(12,2) NOT NULL CHECK (`price` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `product`
--

INSERT INTO `product` (`product_id`, `subcategory_id`, `manufacturer_id`, `name`, `image_path`, `description`, `composition`, `price`) VALUES
(1, 1, 1, 'Кроссовки для бега', '', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', 101.00),
(2, 1, 1, 'Кеды для зала', '', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 21.00),
(3, 1, 1, 'Кроссовки для бега — облегчённая модель', '', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', 10.00),
(4, 1, 1, 'Кеды для зала — усиленная модель', '', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 221.00),
(5, 1, 1, 'Кроссовки для бега — резервная модель', '', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 51.00);

-- --------------------------------------------------------

--
-- Структура таблицы `sales_order`
--

CREATE TABLE `sales_order` (
  `order_id` bigint(20) NOT NULL,
  `customer_id` bigint(20) NOT NULL,
  `ordered_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `sales_order`
--

INSERT INTO `sales_order` (`order_id`, `customer_id`, `ordered_at`) VALUES
(1, 1, '2026-09-01 10:00:00'),
(2, 1, '2026-12-19 21:51:43'),
(3, 2, '2026-12-19 22:01:27'),
(4, 2, '2026-12-19 22:43:34'),
(7, 2, '2026-12-19 22:47:50');

-- --------------------------------------------------------

--
-- Структура таблицы `size`
--

CREATE TABLE `size` (
  `size_id` bigint(20) NOT NULL,
  `label` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `size`
--

INSERT INTO `size` (`size_id`, `label`) VALUES
(1, '38'),
(2, '39');

-- --------------------------------------------------------

--
-- Структура таблицы `stock_item`
--

CREATE TABLE `stock_item` (
  `item_id` bigint(20) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `size_id` bigint(20) NOT NULL,
  `available` int(11) NOT NULL CHECK (`available` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stock_item`
--

INSERT INTO `stock_item` (`item_id`, `product_id`, `size_id`, `available`) VALUES
(1, 1, 1, 3),
(2, 1, 2, 1),
(3, 2, 1, 1),
(4, 2, 2, 0),
(5, 3, 1, 2),
(6, 3, 2, 1),
(7, 4, 1, 2),
(8, 4, 2, 1),
(9, 5, 1, 2),
(10, 5, 2, 0);

-- --------------------------------------------------------

--
-- Структура таблицы `subcategory`
--

CREATE TABLE `subcategory` (
  `subcategory_id` bigint(20) NOT NULL,
  `category_id` bigint(20) NOT NULL,
  `name` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `subcategory`
--

INSERT INTO `subcategory` (`subcategory_id`, `category_id`, `name`) VALUES
(1, 1, 'Основной ассортимент');

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `v_low_stock`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `v_low_stock` (
`category` varchar(120)
,`product` varchar(200)
,`size` varchar(30)
,`remaining_stock` int(11)
);

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `v_manufacturer_sales`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `v_manufacturer_sales` (
`manufacturer` varchar(120)
,`total_quantity` decimal(32,0)
,`total_revenue` decimal(44,2)
);

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `app_role`
--
ALTER TABLE `app_role`
  ADD PRIMARY KEY (`role_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Индексы таблицы `category`
--
ALTER TABLE `category`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Индексы таблицы `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`customer_id`),
  ADD UNIQUE KEY `login` (`login`),
  ADD KEY `role_id` (`role_id`);

--
-- Индексы таблицы `manufacturer`
--
ALTER TABLE `manufacturer`
  ADD PRIMARY KEY (`manufacturer_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Индексы таблицы `order_line`
--
ALTER TABLE `order_line`
  ADD PRIMARY KEY (`order_id`,`item_id`),
  ADD KEY `item_id` (`item_id`);

--
-- Индексы таблицы `product`
--
ALTER TABLE `product`
  ADD PRIMARY KEY (`product_id`),
  ADD UNIQUE KEY `name` (`name`,`manufacturer_id`),
  ADD KEY `subcategory_id` (`subcategory_id`),
  ADD KEY `manufacturer_id` (`manufacturer_id`);

--
-- Индексы таблицы `sales_order`
--
ALTER TABLE `sales_order`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `customer_id` (`customer_id`);

--
-- Индексы таблицы `size`
--
ALTER TABLE `size`
  ADD PRIMARY KEY (`size_id`),
  ADD UNIQUE KEY `label` (`label`);

--
-- Индексы таблицы `stock_item`
--
ALTER TABLE `stock_item`
  ADD PRIMARY KEY (`item_id`),
  ADD UNIQUE KEY `product_id` (`product_id`,`size_id`),
  ADD KEY `size_id` (`size_id`),
  ADD KEY `idx_stock_item_product` (`product_id`);

--
-- Индексы таблицы `subcategory`
--
ALTER TABLE `subcategory`
  ADD PRIMARY KEY (`subcategory_id`),
  ADD UNIQUE KEY `category_id` (`category_id`,`name`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `app_role`
--
ALTER TABLE `app_role`
  MODIFY `role_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT для таблицы `category`
--
ALTER TABLE `category`
  MODIFY `category_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `customer`
--
ALTER TABLE `customer`
  MODIFY `customer_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `manufacturer`
--
ALTER TABLE `manufacturer`
  MODIFY `manufacturer_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT для таблицы `product`
--
ALTER TABLE `product`
  MODIFY `product_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT для таблицы `sales_order`
--
ALTER TABLE `sales_order`
  MODIFY `order_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT для таблицы `size`
--
ALTER TABLE `size`
  MODIFY `size_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `stock_item`
--
ALTER TABLE `stock_item`
  MODIFY `item_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT для таблицы `subcategory`
--
ALTER TABLE `subcategory`
  MODIFY `subcategory_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

-- --------------------------------------------------------

--
-- Структура для представления `v_low_stock`
--
DROP TABLE IF EXISTS `v_low_stock`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_low_stock`  AS SELECT `c`.`name` AS `category`, `p`.`name` AS `product`, `s`.`label` AS `size`, `si`.`available` AS `remaining_stock` FROM ((((`stock_item` `si` join `product` `p` on(`p`.`product_id` = `si`.`product_id`)) join `subcategory` `sc` on(`sc`.`subcategory_id` = `p`.`subcategory_id`)) join `category` `c` on(`c`.`category_id` = `sc`.`category_id`)) join `size` `s` on(`s`.`size_id` = `si`.`size_id`)) WHERE `si`.`available` < 3 ;

-- --------------------------------------------------------

--
-- Структура для представления `v_manufacturer_sales`
--
DROP TABLE IF EXISTS `v_manufacturer_sales`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_manufacturer_sales`  AS SELECT `m`.`name` AS `manufacturer`, sum(`ol`.`quantity`) AS `total_quantity`, sum(`ol`.`quantity` * `ol`.`unit_price`) AS `total_revenue` FROM (((`order_line` `ol` join `stock_item` `si` on(`si`.`item_id` = `ol`.`item_id`)) join `product` `p` on(`p`.`product_id` = `si`.`product_id`)) join `manufacturer` `m` on(`m`.`manufacturer_id` = `p`.`manufacturer_id`)) GROUP BY `m`.`manufacturer_id`, `m`.`name` ;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `customer`
--
ALTER TABLE `customer`
  ADD CONSTRAINT `customer_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `app_role` (`role_id`);

--
-- Ограничения внешнего ключа таблицы `order_line`
--
ALTER TABLE `order_line`
  ADD CONSTRAINT `order_line_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `sales_order` (`order_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_line_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `stock_item` (`item_id`);

--
-- Ограничения внешнего ключа таблицы `product`
--
ALTER TABLE `product`
  ADD CONSTRAINT `product_ibfk_1` FOREIGN KEY (`subcategory_id`) REFERENCES `subcategory` (`subcategory_id`),
  ADD CONSTRAINT `product_ibfk_2` FOREIGN KEY (`manufacturer_id`) REFERENCES `manufacturer` (`manufacturer_id`);

--
-- Ограничения внешнего ключа таблицы `sales_order`
--
ALTER TABLE `sales_order`
  ADD CONSTRAINT `sales_order_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`);

--
-- Ограничения внешнего ключа таблицы `stock_item`
--
ALTER TABLE `stock_item`
  ADD CONSTRAINT `stock_item_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`),
  ADD CONSTRAINT `stock_item_ibfk_2` FOREIGN KEY (`size_id`) REFERENCES `size` (`size_id`);

--
-- Ограничения внешнего ключа таблицы `subcategory`
--
ALTER TABLE `subcategory`
  ADD CONSTRAINT `subcategory_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `category` (`category_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
