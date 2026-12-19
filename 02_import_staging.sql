
USE pm11_v01;

CREATE TABLE import_products (
    category VARCHAR(120),
    subcategory VARCHAR(120),
    image_path VARCHAR(255),
    name VARCHAR(200),
    manufacturer VARCHAR(120),
    description TEXT,
    composition TEXT,
    price DECIMAL(12,2)
) ENGINE=InnoDB;

CREATE TABLE import_sizes (
    label VARCHAR(30)
) ENGINE=InnoDB;

CREATE TABLE import_stock (
    name VARCHAR(200),
    manufacturer VARCHAR(120),
    size VARCHAR(30),
    available INT
) ENGINE=InnoDB;

CREATE TABLE import_users (
    last_name VARCHAR(80),
    first_name VARCHAR(80),
    patronymic VARCHAR(80),
    login VARCHAR(80),
    role VARCHAR(80)
) ENGINE=InnoDB;

CREATE TABLE import_orders (
    order_id BIGINT,
    ordered_at DATETIME,
    full_name VARCHAR(250),
    category VARCHAR(120),
    name VARCHAR(200),
    manufacturer VARCHAR(120),
    size VARCHAR(30),
    quantity INT,
    unit_price DECIMAL(12,2)
) ENGINE=InnoDB;
