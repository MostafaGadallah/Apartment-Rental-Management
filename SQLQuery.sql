 --CREATE DATABASE Rentals

 --ON PRIMARY
 --(
 --   NAME = Rentals_Primary,
 --   FILENAME = 'C:\sqlRentals.mdf',
 --   SIZE = 10MB,
 --   MAXSIZE = 100MB,
 --   FILEGROWTH = 5MB
 --),

 --(
 --   NAME = Rentals_Secondary,
 --   FILENAME = 'C:\sqlRentals_Secondary.ndf',
 --   SIZE = 10MB,
 --   MAXSIZE = 100MB,
 --   FILEGROWTH = 5MB
 --)

 --LOG ON
 --(
 --   NAME = Rentals_Log,
 --   FILENAME = 'C:\sqlRentals_Log.ldf',
 --   SIZE = 5MB,
 --   MAXSIZE = 50MB,
 --   FILEGROWTH = 5MB
 --),

 --(
 --   NAME = Rentals_Log2,
 --   FILENAME = 'C:\sqlRentals_Log2.ldf',
 --   SIZE = 5MB,
 --   MAXSIZE = 50MB,
 --   FILEGROWTH = 5MB
 --);
 drop table if exists property_owners;
 drop table if exists maintenance_requests;
 drop table if exists payments;
 drop table if exists owners;
 drop table if exists leases;
 drop table if exists tenants;
 drop table if exists properties;


 Drop view if exists vw_available_properties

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


Insert INTO owners (name, email, phone, job, birthday) VALUES
('Ahmed Hassan', 'ahmed.hassan@gmail.com', '01012345678', 'Software Engineer', '1985-06-15'),
('Mahmoud Ahmed', 'mahmoud.ahmed@gmail.com', '01087654321', 'Graphic Designer', '1990-03-20'),
('Karim Ali', 'karim.ali@gmail.com', '01011111111', 'Sales Associate', '1988-11-30'),
('Yasser Hassan', 'yasser.hassan@gmail.com', '01022222222', 'Marketing Specialist', '1987-09-10'),
('Nader Youssef', 'nader.youssef@gmail.com', '01033333333', 'Human Resources Manager', '1986-07-25');


-- ----------------

insert INTO properties (name, price, location, city, country, status) VALUES
('Sunny Apartment', 1200.00, '123 Main St', 'Cairo', 'Egypt', 'available'),
('Cozy Cottage', 800.00, '456 Elm St', 'Alexandria', 'Egypt', 'available'),
('Modern Loft', 1500.00, '789 Oak St', 'Giza', 'Egypt', 'available'),
('Beachfront Villa', 2500.00, '321 Beach Rd', 'Hurghada', 'Egypt', 'available'),
('Mountain Cabin', 1000.00, '654 Pine St', 'Aswan', 'Egypt', 'available');


-- ----------------

insert INTO property_owners (property_id, owner_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);


-- =============================
insert INTO tenants (name, email, phone, job, nationality, birthday, national_num, passport_num) VALUES
('Mostafa Mahmoud', 'Mostafa.Mahmoud@gmail.com', '01024355185', 'Teacher', 'Egyptian', '1992-04-12', '123456789', 'P123456789'),
('Hazem Genedy', 'hazem.genedy@gmail.com', '01012345678', 'Doctor', 'Egyptian', '1990-08-20', '987654321', 'P987654321'),
('John Adel', 'john.adel@gmail.com', '01098765432', 'Engineer', 'Egyptian', '1991-12-05', '456789123', 'P456789123'),
('Mazen Ibrahim', 'mazen.ibrahim@gmail.com', '01055555555', 'Architect', 'Egyptian', '1989-01-15', '321654987', 'P321654987'),
('Yoeel Ayman', 'yoeel.ayman@gmail.com', '01011111111', 'Artist', 'Egyptian', '1993-06-30', '789123456', 'P789123456'),
('John Yasser', 'john.yasser@gmail.com', '01022222222', 'Journalist', 'Egyptian', '1990-11-10', '345678912', 'P345678912');


-- ============================

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(1, 1, '2024-01-01', '2024-12-31', 1200.00, 1200.00, 'active');

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(2, 2, '2024-02-01', '2025-01-31', 800.00, 800.00, 'active');

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(3, 3, '2024-03-01', '2025-02-28', 1500.00, 1500.00, 'active');

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(4, 4, '2024-04-01', '2025-03-31', 2500.00, 2500.00, 'active');

insert INTO leases (tenant_id, property_id, start_date, end_date, monthly_rent, sec_deposit, status) VALUES
(5, 5, '2024-05-01', '2025-04-30', 1000.00, 1000.00, 'active');

-- ==============================

insert INTO payments (lease_id, amount, date, method, gateway, status) VALUES
(1, 1200.00, '2024-01-01', 'Credit Card', 'PayPal', 'completed'),
(2, 800.00, '2024-02-01', 'Bank Transfer', NULL, 'completed'),
(3, 1500.00, '2024-03-01', 'Cash', NULL, 'completed'),
(4, 2500.00, '2024-04-01', 'Credit Card', 'Stripe', 'completed'),
(5, 1000.00, '2024-05-01', 'Bank Transfer', NULL, 'failed');

-- ===============================

insert INTO maintenance_requests (property_id, tenant_id, title, body, department, priority, status, media_url) VALUES
(1, 1, 'Leaking Faucet', 'The faucet in the kitchen is leaking and needs to be fixed.', 'Plumbing', 'high', 'open', NULL),
(2, 2, 'Broken Heater', 'The heater is not working properly and needs repair.', 'HVAC', 'medium', 'in_progress', NULL),
(3, 3, 'Electrical Issue', 'There are frequent power outages in the apartment.', 'Electrical', 'urgent', 'open', NULL),
(4, 4, 'Pest Infestation', 'There are pests in the living room that need to be addressed.', 'Pest Control', 'high', 'open', NULL),
(5, 5, 'Roof Leak', 'There is a leak in the roof that needs immediate attention.', 'Roofing', 'urgent', 'open', NULL);


-- ==================================== update ==============================

update owners set job = 'Sales Manager' where email = 'Mostafa.Mahmoud@gmail.com';

update properties set status = 'rented' where property_id In (select property_id from leases where status = 'active');

update properties set status = 'maintenance' where property_id = 3;

update leases set monthly_rent = monthly_rent + 500 where lease_id = 3;

update maintenance_requests set status = 'resolved', updated_at = GETDATE() where property_id = 1 and title = 'Leaking Faucet';
-- ==================================== delete ==============================
Delete from payments where status = 'failed'

Delete from maintenance_requests where request_id = (select max(request_id) from maintenance_requests where title = 'Pest Infestation' and property_id = 4);

-- ==================================== truncate ==============================

DROP TABLE IF EXISTS payments_backup;
SELECT * INTO payments_backup FROM payments;
TRUNCATE TABLE payments_backup;
DROP TABLE payments_backup;

-------------------------------- part 2 - select queries ---------------------------------
select owner_id as id , name ,reg_date from owners
Where job like 'sof%' or reg_date < '01-01-2026'
order by name asc

select * from properties as props
where price between 1000 and 2000 
order by props.price desc 

select * from maintenance_requests as "maintenance requests" 
where status = 'Open' and priority = 'high'
order by request_date desc 

select * from properties as props
where price > (
    select AVG(price) from properties
)
order by props.price desc

-- part 3 - join queries


--inner
select name , title , property_id , status ,priority from maintenance_requests
inner join tenants on tenants.tenant_id = maintenance_requests.tenant_id 

--Left with 3 tables
SELECT 
    p.property_id AS Property_ID,
    p.name AS Property_Name,
    p.status AS Property_Status,
    o.name AS Owner_Name,
    o.phone AS Owner_Phone
FROM properties AS p
LEFT JOIN property_owners AS po 
    ON p.property_id = po.property_id
LEFT JOIN owners AS o 
    ON po.owner_id = o.owner_id;

--Right 
select tenants.tenant_id, tenants.name, tenants.phone, leases.lease_id, leases.start_date, leases.monthly_rent
from leases
right join tenants on leases.tenant_id = tenants.tenant_id;

--full
select properties.property_id, properties.name, properties.city, maintenance_requests.request_id, maintenance_requests.title, maintenance_requests.status
from properties
full outer join maintenance_requests on properties.property_id = maintenance_requests.property_id;


--  part 4 - aggregation queries

-- COUNT + HAVING
SELECT city, COUNT(*) AS property_count
FROM properties
GROUP BY city
HAVING COUNT(*) >= 1;

-- AVG
SELECT city, CAST(AVG(price) AS DECIMAL(12,2)) AS avg_price
FROM properties
GROUP BY city;

-- SUM
SELECT status, SUM(monthly_rent) AS total_monthly_rent
FROM leases
GROUP BY status;

-- MAX
SELECT city, MAX(price) AS most_expensive
FROM properties
GROUP BY city;

-- MIN
SELECT status, MIN(monthly_rent) AS cheapest_lease
FROM leases
GROUP BY status;

-- part 5 - views

-- view 1: single table
GO
CREATE VIEW vw_available_properties AS
SELECT property_id, name, city, price
FROM properties;


-- view 2: JOIN + GROUP BY
GO
CREATE VIEW vw_owner_property_count AS
SELECT o.owner_id, o.name, COUNT(po.property_id) AS property_count
FROM owners AS o
LEFT JOIN property_owners AS po ON po.owner_id = o.owner_id
GROUP BY o.owner_id, o.name;

-- use both
SELECT * FROM vw_available_properties;
SELECT * FROM vw_owner_property_count ORDER BY property_count DESC;

-- drop one
DROP VIEW vw_owner_property_count;