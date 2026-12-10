--CREATE DATABASE Rentals

--ON PRIMARY
--(
--    NAME = Rentals_Primary,
--    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\Rentals.mdf',
--    SIZE = 10MB,
--    MAXSIZE = 100MB,
--    FILEGROWTH = 5MB
--),

--(
--    NAME = Rentals_Secondary,
--    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\Rentals_Secondary.ndf',
--    SIZE = 10MB,
--    MAXSIZE = 100MB,
--    FILEGROWTH = 5MB
--)

--LOG ON
--(
--    NAME = Rentals_Log,
--    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\Rentals_Log.ldf',
--    SIZE = 5MB,
--    MAXSIZE = 50MB,
--    FILEGROWTH = 5MB
--),

--(
--    NAME = Rentals_Log2,
--    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\Rentals_Log2.ldf',
--    SIZE = 5MB,
--    MAXSIZE = 50MB,
--    FILEGROWTH = 5MB
--);

USE Rentals;

CREATE TABLE owners (
    owner_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    job VARCHAR(100),
    birthday DATE,
    reg_date DATE DEFAULT GETDATE() NOT NULL
);

CREATE TABLE properties (
    property_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(12, 2) NOT NULL,
    location VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    status VARCHAR(50) DEFAULT 'available' NOT NULL,
    created_at DATETIME DEFAULT GETDATE() NOT NULL,
    
    -- Constraints
    CONSTRAINT chk_properties_price CHECK (price > 0),
    CONSTRAINT chk_properties_status CHECK (status IN ('available', 'rented', 'maintenance'))
);

CREATE TABLE property_owners (
    property_id INT NOT NULL,
    owner_id INT NOT NULL,
    PRIMARY KEY (property_id, owner_id),
    CONSTRAINT fk_po_properties FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    CONSTRAINT fk_po_owners FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE CASCADE
);

CREATE TABLE tenants (
    tenant_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    job VARCHAR(100),
    nationality VARCHAR(50) NOT NULL,
    birthday DATE NOT NULL,
    national_num VARCHAR(50) UNIQUE,
    passport_num VARCHAR(50) UNIQUE,
    created_at DATETIME DEFAULT GETDATE() NOT NULL
);

CREATE TABLE leases (
    lease_id INT IDENTITY(1,1) PRIMARY KEY,
    tenant_id INT NOT NULL,
    property_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    monthly_rent DECIMAL(10, 2) NOT NULL,
    sec_deposit DECIMAL(10, 2) DEFAULT 0.00 NOT NULL,
    status VARCHAR(50) DEFAULT 'active' NOT NULL,
    url VARCHAR(255),
    created_at DATETIME DEFAULT GETDATE() NOT NULL,

    -- Foreign Key Constraints
    CONSTRAINT fk_leases_tenants FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE NO ACTION,
    CONSTRAINT fk_leases_properties FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE NO ACTION,
    
    -- Check Constraints
    CONSTRAINT chk_leases_rent CHECK (monthly_rent > 0),
    CONSTRAINT chk_leases_deposit CHECK (sec_deposit >= 0),
    CONSTRAINT chk_leases_status CHECK (status IN ('active', 'expired', 'terminated')),
    CONSTRAINT chk_leases_dates CHECK (end_date > start_date)
);

CREATE TABLE payments (
    payment_id INT IDENTITY(1,1) PRIMARY KEY,
    lease_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    date DATE DEFAULT GETDATE() NOT NULL,
    method VARCHAR(50) NOT NULL,
    gateway VARCHAR(50),
    status VARCHAR(50) DEFAULT 'completed' NOT NULL,
    created_at DATETIME DEFAULT GETDATE() NOT NULL,

    -- Foreign Key Constraint
    CONSTRAINT fk_payments_leases FOREIGN KEY (lease_id) REFERENCES leases(lease_id) ON DELETE CASCADE,

    -- Check Constraints
    CONSTRAINT chk_payments_amount CHECK (amount > 0),
    CONSTRAINT chk_payments_status CHECK (status IN ('pending', 'completed', 'failed', 'refunded'))
);

CREATE TABLE maintenance_requests (
    request_id INT IDENTITY(1,1) PRIMARY KEY,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    body VARCHAR(MAX) NOT NULL,
    department VARCHAR(100),
    priority VARCHAR(20) DEFAULT 'medium' NOT NULL,
    status VARCHAR(50) DEFAULT 'open' NOT NULL,
    media_url VARCHAR(255),
    request_date DATE DEFAULT GETDATE() NOT NULL,
    created_at DATETIME DEFAULT GETDATE() NOT NULL,
    updated_at DATETIME DEFAULT GETDATE() NOT NULL,

    -- Foreign Key Constraints
    CONSTRAINT fk_requests_properties FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    CONSTRAINT fk_requests_tenants FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE CASCADE,

    -- Check Constraints
    CONSTRAINT chk_requests_priority CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    CONSTRAINT chk_requests_status CHECK (status IN ('open', 'in_progress', 'resolved', 'closed'))
);

-- ----------------------------------------------------------------phase 2-------------------------------------------------------------------------------

Declare @own_ahmed INT, @own_mahmoud INT, @own_karim INT, @own_yasser INT, @own_nader INT;
Declare @prop_sunny INT, @prop_cozy INT, @prop_modern INT, @prop_beachfront INT, @prop_mountain INT;
declare @tenant_ali INT, @tenant_nour INT, @tenant_hanna INT, @tenant_tarek INT, @tenant_yarra INT, @tenant_sobhy INT;
declare @lease_ali INT, @lease_nour INT, @lease_hanna INT, @lease_tarek INT, @lease_yarra INT, @lease_sobhy INT;

Insert INTO owners (name, email, phone, job, birthday) VALUES
('Ahmed Hassan', 'ahmed.hassan@example.com', '555-1234', 'Software Engineer', '1985-06-15'),
('Mahmoud Ahmed', 'mahmoud.ahmed@example.com', '555-5678', 'Graphic Designer', '1990-03-20'),
('Karim Ali', 'karim.ali@example.com', '555-9012', 'Sales Associate', '1988-11-30'),
('Yasser Hassan', 'yasser.hassan@example.com', '555-3456', 'Marketing Specialist', '1987-09-10'),
('Nader Youssef', 'nader.youssef@example.com', '555-7890', 'Human Resources Manager', '1986-07-25');

Select @own_ahmed = OWNER_ID from owners where email = 'ahmed.hassan@example.com';
Select @own_mahmoud = OWNER_ID from owners where email = 'mahmoud.ahmed@example.com';
Select @own_karim = OWNER_ID from owners where email = 'karim.ali@example.com';
Select @own_yasser = OWNER_ID from owners where email = 'yasser.hassan@example.com';
Select @own_nader = OWNER_ID from owners where email = 'nader.youssef@example.com';

-- ----------------

insert INTO properties (name, price, location, city, country, status) VALUES
('Sunny Apartment', 1200.00, '123 Main St', 'Cairo', 'Egypt', 'available'),
('Cozy Cottage', 800.00, '456 Elm St', 'Alexandria', 'Egypt', 'available'),
('Modern Loft', 1500.00, '789 Oak St', 'Giza', 'Egypt', 'available'),
('Beachfront Villa', 2500.00, '321 Beach Rd', 'Hurghada', 'Egypt', 'available'),
('Mountain Cabin', 1000.00, '654 Pine St', 'Aswan', 'Egypt', 'available');

Select @prop_sunny = PROPERTY_ID from properties where name = 'Sunny Apartment';
Select @prop_cozy = PROPERTY_ID from properties where name = 'Cozy Cottage';
Select @prop_modern = PROPERTY_ID from properties where name = 'Modern Loft';
Select @prop_beachfront = PROPERTY_ID from properties where name = 'Beachfront Villa';
Select @prop_mountain = PROPERTY_ID from properties where name = 'Mountain Cabin';

-- ----------------

insert INTO property_owners (property_id, owner_id) VALUES
(@prop_sunny, @own_ahmed),
(@prop_cozy, @own_mahmoud),
(@prop_modern, @own_karim),
(@prop_beachfront, @own_yasser),
(@prop_mountain, @own_nader);


-- =============================

insert INTO tenants (name, email, phone, job, nationality, birthday, national_num, passport_num) VALUES
('Ali Mohamed', 'ali.mohamed@example.com', '555-1111', 'Teacher', 'Egyptian', '1992-04-12', '123456789', 'P123456789'),
('Nour Eldin', 'nour.eldin@example.com', '555-2222', 'Doctor', 'Egyptian', '1990-08-20', '987654321', 'P987654321'),
('Hanna Khaled', 'hanna.khaled@example.com', '555-3333', 'Engineer', 'Egyptian', '1991-12-05', '456789123', 'P456789123'),
('Tarek Samir', 'tarek.samir@example.com', '555-4444', 'Architect', 'Egyptian', '1989-01-15', '321654987', 'P321654987'),
('Yarra Youssef', 'yarra.youssef@example.com', '555-5555', 'Artist', 'Egyptian', '1993-06-30', '789123456', 'P789123456'),
('Sobhy Mohamed', 'sobhy.mohamed@example.com', '555-6666', 'Journalist', 'Egyptian', '1990-11-10', '345678912', 'P345678912');

Select @tenant_ali = TENANT_ID from tenants where email = 'ali.mohamed@example.com';
Select @tenant_nour = TENANT_ID from tenants where email = 'nour.eldin@example.com';
Select @tenant_hanna = TENANT_ID from tenants where email = 'hanna.khaled@example.com';
Select @tenant_tarek = TENANT_ID from tenants where email = 'tarek.samir@example.com';
Select @tenant_yarra = TENANT_ID from tenants where email = 'yarra.youssef@example.com';
Select @tenant_sobhy = TENANT_ID from tenants where email = 'sobhy.mohamed@example.com';

-- ============================

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(@tenant_ali, @prop_sunny, '2024-01-01', '2024-12-31', 1200.00, 1200.00, 'active');
set @lease_ali = SCOPE_IDENTITY();

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(@tenant_nour, @prop_cozy, '2024-02-01', '2025-01-31', 800.00, 800.00, 'active');
set @lease_nour = SCOPE_IDENTITY();

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(@tenant_hanna, @prop_modern, '2024-03-01', '2025-02-28', 1500.00, 1500.00, 'active');
set @lease_hanna = SCOPE_IDENTITY();

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(@tenant_tarek, @prop_beachfront, '2024-04-01', '2025-03-31', 2500.00, 2500.00, 'active');
set @lease_tarek = SCOPE_IDENTITY();

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(@tenant_yarra, @prop_mountain, '2024-05-01', '2025-04-30', 1000.00, 1000.00, 'active');
set @lease_yarra = SCOPE_IDENTITY();

-- ==============================

insert INTO payments (lease_id, amount, date, method, gateway, status) VALUES
(@lease_ali, 1200.00, '2024-01-01', 'Credit Card', 'PayPal', 'completed'),
(@lease_nour, 800.00, '2024-02-01', 'Bank Transfer', NULL, 'completed'),
(@lease_hanna, 1500.00, '2024-03-01', 'Cash', NULL, 'completed'),
(@lease_tarek, 2500.00, '2024-04-01', 'Credit Card', 'Stripe', 'completed'),
(@lease_yarra, 1000.00, '2024-05-01', 'Bank Transfer', NULL, 'completed');


-- ===============================

insert INTO maintenance_requests (property_id, tenant_id, title, body, department, priority, status, media_url) VALUES
(@prop_sunny, @tenant_ali, 'Leaking Faucet', 'The faucet in the kitchen is leaking and needs to be fixed.', 'Plumbing', 'high', 'open', NULL),
(@prop_cozy, @tenant_nour, 'Broken Heater', 'The heater is not working properly and needs repair.', 'HVAC', 'medium', 'in_progress', NULL),
(@prop_modern, @tenant_hanna, 'Electrical Issue', 'There are frequent power outages in the apartment.', 'Electrical', 'urgent', 'open', NULL),
(@prop_beachfront, @tenant_tarek, 'Pest Infestation', 'There are pests in the living room that need to be addressed.', 'Pest Control', 'high', 'open', NULL),
(@prop_mountain, @tenant_yarra, 'Roof Leak', 'There is a leak in the roof that needs immediate attention.', 'Roofing', 'urgent', 'open', NULL);



-- ==================================== update ==============================

update owners set job = 'Sales Manager' where email = 'ali.mohamed@example.com';

update properties set status = 'rented' where property_id In  (select property_id from leases where status = 'active');

update properties set status = 'maintenance' where property_id = @prop_modern

update leases set monthly_rent = monthly_rent + 500 where lease_id = @lease_hanna;

update maintenance_requests set status = 'resolved', updated_at = GETDATE() where property_id = @prop_sunny and title = 'Leaking Faucet';
-- ==================================== delete ==============================
Delete from payments where status = 'failed'

Delete from maintenance_requests where request_id = (select max(request_id) from maintenance_requests where title = 'Pest Infestation' and property_id = @prop_beachfront);

-- ==================================== check ==============================

select owners as table_name, count(*) as row_count from owners

union all select properties , count(*) from properties
union all select property_owners , count(*) from property_owners
union all select tenants , count(*) from tenants
union all select leases , count(*) from leases
union all select payments , count(*) from payments
union all select maintenance_requests , count(*) from maintenance_requests;