-- 1. CUSTOMERS Table (Source for 1:M Relationship)
-- Stores customer details.
CREATE TABLE CUSTOMERS (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL, -- Ensures unique login/contact
    phone VARCHAR(20)
);

-- 2. PRODUCTS Table
-- Stores inventory and pricing information.

CREATE TABLE PRODUCTS (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    -- Price must be a positive value
    CHECK (price > 0),
    -- Stock must be zero or more
    CHECK (stock_quantity >= 0) 
);

-- 3. CATEGORIES Table
-- Stores names of product categories (e.g., "Electronics").
CREATE TABLE CATEGORIES (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL
);

-- 4. ORDERS Table 
-- Related to CUSTOMERS and SHIPMENTS.
CREATE TABLE ORDERS (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    -- Foreign Key: Link order to the customer who placed it (1:M)
    CONSTRAINT fk_customer
        FOREIGN KEY (customer_id) 
        REFERENCES CUSTOMERS(customer_id)
        ON DELETE RESTRICT -- Do not allow deleting a customer with existing orders
);

-- 5. ORDER_ITEMS Table
-- Stores the items and quantities within a specific order.

CREATE TABLE ORDER_ITEMS (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price_at_order DECIMAL(10, 2) NOT NULL, -- Records price at time of purchase
    -- Quantity must be positive
    CHECK (quantity > 0),
    -- Foreign Key: Link order item to the specific order
    CONSTRAINT fk_order
        FOREIGN KEY (order_id) 
        REFERENCES ORDERS(order_id)
        ON DELETE CASCADE, -- If an order is deleted, its items are deleted
    -- Foreign Key: Link order item to the product purchased
    CONSTRAINT fk_product
        FOREIGN KEY (product_id) 
        REFERENCES PRODUCTS(product_id)
        ON DELETE RESTRICT
);

-- 6. PRODUCT_CATEGORIES Table
-- Associates products with one or more categories.
CREATE TABLE PRODUCT_CATEGORIES (
    product_id INT NOT NULL,
    category_id INT NOT NULL,
    -- Composite Primary Key: To ensure a product-category pair is unique
    PRIMARY KEY (product_id, category_id),
    CONSTRAINT fk_prod_cat_product
        FOREIGN KEY (product_id) 
        REFERENCES PRODUCTS(product_id)
        ON DELETE CASCADE,
    -- Foreign Key: Link category to the junction table
    CONSTRAINT fk_prod_cat_category
        FOREIGN KEY (category_id) 
        REFERENCES CATEGORIES(category_id)
        ON DELETE RESTRICT
);

-- 7. SHIPMENTS Table
-- Stores logistics and tracking information for a completed order.
CREATE TABLE SHIPMENTS (
    shipment_id SERIAL PRIMARY KEY,
    order_id INT UNIQUE NOT NULL, -- ensures only one shipment per order_id
    tracking_number VARCHAR(100) UNIQUE NOT NULL,
    ship_date DATE NOT NULL,
    delivery_address VARCHAR(255) NOT NULL,
    
    -- Foreign Key
    CONSTRAINT fk_shipment_order
        FOREIGN KEY (order_id) 
        REFERENCES ORDERS(order_id)
        ON DELETE CASCADE
);
