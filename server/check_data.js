const mongoose = require('mongoose');
const Citizen = require('./models/Citizen.model');
require('dotenv').config();

async function checkData() {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/nira_system');
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);

    const count = await Citizen.countDocuments({
        deletedAt: null,
        createdAt: { $gte: sevenDaysAgo }
    });

    console.log(`Citizens registered in last 7 days: ${count}`);

    const allCount = await Citizen.countDocuments({ deletedAt: null });
    console.log(`Total active citizens: ${allCount}`);

    const sample = await Citizen.findOne({ deletedAt: null }).sort({ createdAt: -1 });
    if (sample) {
        console.log(`Latest citizen created at: ${sample.createdAt}`);
    }

    process.exit(0);
}

checkData();
