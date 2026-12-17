-- Correct the seeded demo password hash for databases that already applied V4.
UPDATE users
SET password_hash = '$2a$10$m2pf69KqDBjbAFK4Ihf9c.Lwj0hBn6NcTXOfVczVTHEMY/q1.gNGW'
WHERE email IN (
    'aarav@ledgerpay.in',
    'priya@ledgerpay.in',
    'rohan@ledgerpay.in',
    'neha@ledgerpay.in',
    'vikram@ledgerpay.in'
);
