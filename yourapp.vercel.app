-- Enums for type safety
CREATE TYPE user_role AS ENUM ('admin', 'user');
CREATE TYPE job_status AS ENUM ('open', 'closed');
CREATE TYPE application_status AS ENUM ('pending', 'accepted', 'rejected');
CREATE TYPE industry_category AS ENUM (
    'construction', 'heavy_machinery', 'transport_logistics', 
    'earthworks', 'cranes', 'concrete', 'industrial', 'agriculture', 
    'maintenance', 'general_contracting'
);

-- Users Table
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255), -- Nullable for Google Auth
    role user_role DEFAULT 'user',
    phone VARCHAR(50),
    company VARCHAR(255),
    location VARCHAR(255),
    profile_completed BOOLEAN DEFAULT FALSE,
    google_id VARCHAR(255) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Admin Jobs Table
CREATE TABLE admin_jobs (
    id SERIAL PRIMARY KEY,
    admin_id INT REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    industry_category industry_category NOT NULL,
    required_services TEXT, -- JSON or comma separated
    budget DECIMAL(12, 2),
    location VARCHAR(255) NOT NULL,
    deadline DATE,
    status job_status DEFAULT 'open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User Listings (Machines/Services)
CREATE TABLE user_listings (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    machine_type VARCHAR(255) NOT NULL, -- e.g., "Excavator CAT 320"
    industry_category industry_category NOT NULL,
    capabilities TEXT, -- Array or stringified JSON
    location VARCHAR(255) NOT NULL,
    availability VARCHAR(50), -- e.g., "Immediate", "2 Weeks"
    price_range VARCHAR(100), -- e.g., "$100-$150/hr"
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Machine Photos
CREATE TABLE machine_photos (
    id SERIAL PRIMARY KEY,
    listing_id INT REFERENCES user_listings(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Applications
CREATE TABLE applications (
    id SERIAL PRIMARY KEY,
    job_id INT REFERENCES admin_jobs(id) ON DELETE CASCADE,
    user_id INT REFERENCES users(id),
    listing_id INT REFERENCES user_listings(id), -- Which machine they are offering
    message TEXT,
    status application_status DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Announcements
CREATE TABLE announcements (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255),
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
