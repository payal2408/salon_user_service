User.create!([
  {
    email: 'admin@salon.com',
    password: 'Admin@12345',
    password_confirmation: 'Admin@12345',
    first_name: 'System',
    last_name: 'Admin',
    role: 'admin',
    active: true
  },
  {
    email: 'owner@glamoursalon.com',
    password: 'Owner@12345',
    password_confirmation: 'Owner@12345',
    first_name: 'Jane',
    last_name: 'Smith',
    phone: '+1-555-100-2000',
    role: 'salon_owner',
    active: true
  },
  {
    email: 'staff@glamoursalon.com',
    password: 'Staff@12345',
    password_confirmation: 'Staff@12345',
    first_name: 'Carlos',
    last_name: 'Rivera',
    phone: '+1-555-200-3000',
    role: 'staff',
    active: true
  },
  {
    email: 'customer@example.com',
    password: 'Customer@12345',
    password_confirmation: 'Customer@12345',
    first_name: 'Alice',
    last_name: 'Johnson',
    phone: '+1-555-300-4000',
    role: 'customer',
    active: true
  }
])

puts "Seeded #{User.count} users"
