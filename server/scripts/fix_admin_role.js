
const mongoose = require('mongoose');
require('dotenv').config({ path: '../.env' }); // Adjust path if running from scripts folder
const User = require('../models/User.model');
const Role = require('../models/Role.model');

const fixAdminRole = async () => {
    try {
        await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/nira_system');
        console.log('✅ Connected to MongoDB');

        // 1. Find the ADMIN Role
        const adminRole = await Role.findOne({ name: 'ADMIN' });
        if (!adminRole) {
            console.error('❌ ADMIN Role not found!');
            process.exit(1);
        }
        console.log('Found ADMIN Role ID:', adminRole._id);

        // 2. Find the user intended to be Admin
        // You can change 'admin' to the specific username
        const username = 'admin';
        const user = await User.findOne({ username: new RegExp(username, 'i') });

        if (!user) {
            console.error(`❌ User '${username}' not found!`);
            // Fallback: Find any user with 'ADMIN' in their (invalid) role string
            const fallbackUser = await User.findOne({ role: 'ADMIN' });
            if (fallbackUser) {
                console.log(`Found user '${fallbackUser.username}' with role string 'ADMIN'. Fix this one?`);
                // Proceed with fallback
                updateUser(fallbackUser, adminRole);
            } else {
                process.exit(1);
            }
        } else {
            await updateUser(user, adminRole);
        }

    } catch (error) {
        console.error('❌ Error:', error);
        process.exit(1);
    }
};

async function updateUser(user, adminRole) {
    console.log(`Checking User: ${user.username}`);
    console.log(`Current Role ID: ${user.roleId}`);
    console.log(`Current Role String: ${user.role}`);

    if (user.roleId.toString() !== adminRole._id.toString()) {
        console.log('⚠️ Mismatch found! Updating Role ID...');
        user.roleId = adminRole._id;
        user.role = 'ADMIN'; // Ensure string matches too
        await user.save();
        console.log('✅ User role fixed to ADMIN successfully.');
    } else {
        console.log('✅ User already has the correct ADMIN Role ID.');
    }
    process.exit(0);
}

fixAdminRole();
