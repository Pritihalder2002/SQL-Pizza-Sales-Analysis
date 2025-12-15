/* =====================================================
   PROJECT: SQL Pizza Sales Analysis
   AUTHOR: Priti Halder
   DATABASE: pizzahut
   ===================================================== */

--------------------------------------------------------
-- CREATE DATABASE (if not exists)
--------------------------------------------------------
IF DB_ID('pizzahut') IS NULL
    CREATE DATABASE pizzahut;
GO

USE pizzahut;
GO


/* =====================================================
   DROP TABLES IF THEY EXIST
   ===================================================== */

IF OBJECT_ID('dbo.order_details', 'U') IS NOT NULL
    DROP TABLE dbo.order_details;

IF OBJECT_ID('dbo.pizzas', 'U') IS NOT NULL
    DROP TABLE dbo.pizzas;

IF OBJECT_ID('dbo.pizza_types', 'U') IS NOT NULL
    DROP TABLE dbo.pizza_types;

IF OBJECT_ID('dbo.orders', 'U') IS NOT NULL
    DROP TABLE dbo.orders;
GO


/* =====================================================
   CREATE TABLE: orders
   ===================================================== */

CREATE TABLE dbo.orders (
    order_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL,
    CONSTRAINT pk_orders PRIMARY KEY (order_id)
);


/* =====================================================
   CREATE TABLE: pizza_types
   ===================================================== */

CREATE TABLE dbo.pizza_types (
    pizza_type_id VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    ingredients VARCHAR(255) NOT NULL,
    CONSTRAINT pk_pizza_types PRIMARY KEY (pizza_type_id)
);


/* =====================================================
   CREATE TABLE: pizzas
   ===================================================== */

CREATE TABLE dbo.pizzas (
    pizza_id VARCHAR(50) NOT NULL,
    pizza_type_id VARCHAR(50) NOT NULL,
    size VARCHAR(10) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    CONSTRAINT pk_pizzas PRIMARY KEY (pizza_id),
    CONSTRAINT fk_pizzas_pizza_types
        FOREIGN KEY (pizza_type_id)
        REFERENCES dbo.pizza_types(pizza_type_id)
);


/* =====================================================
   CREATE TABLE: order_details
   ===================================================== */

CREATE TABLE dbo.order_details (
    order_details_id INT NOT NULL,
    order_id INT NOT NULL,
    pizza_id VARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    CONSTRAINT pk_order_details PRIMARY KEY (order_details_id),
    CONSTRAINT fk_order_details_orders
        FOREIGN KEY (order_id)
        REFERENCES dbo.orders(order_id),
    CONSTRAINT fk_order_details_pizzas
        FOREIGN KEY (pizza_id)
        REFERENCES dbo.pizzas(pizza_id)
);


/* =====================================================
   BULK INSERT DATA
   Folder: D:\SQLPizzaSalesProject
   ===================================================== */

BULK INSERT dbo.orders
FROM 'D:\SQLPizzaSalesProject\orders.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT dbo.pizza_types
FROM 'D:\SQLPizzaSalesProject\pizza_types.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT dbo.pizzas
FROM 'D:\SQLPizzaSalesProject\pizzas.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT dbo.order_details
FROM 'D:\SQLPizzaSalesProject\order_details.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
