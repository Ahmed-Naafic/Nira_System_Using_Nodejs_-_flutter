/**
 * Report Service
 * Provides reporting functionality
 */

const Citizen = require('../models/Citizen.model');
const User = require('../models/User.model');
const Activity = require('../models/Activity.model');

class ReportService {
  /**
   * Get citizen registration report
   */
  static async getCitizenReport(startDate, endDate) {
    const query = { deletedAt: null };
    
    if (startDate || endDate) {
      query.createdAt = {};
      if (startDate) query.createdAt.$gte = new Date(startDate);
      if (endDate) query.createdAt.$lte = new Date(endDate);
    }

    const citizens = await Citizen.find(query).sort({ createdAt: -1 });
    
    return {
      total: citizens.length,
      byGender: {
        MALE: citizens.filter(c => c.gender === 'MALE').length,
        FEMALE: citizens.filter(c => c.gender === 'FEMALE').length
      },
      byStatus: {
        ACTIVE: citizens.filter(c => c.status === 'ACTIVE').length,
        DECEASED: citizens.filter(c => c.status === 'DECEASED').length
      },
      data: citizens
    };
  }

  /**
   * Get registration statistics
   */
  static async getRegistrationStats(startDate, endDate) {
    const query = { deletedAt: null };
    
    if (startDate || endDate) {
      query.createdAt = {};
      if (startDate) query.createdAt.$gte = new Date(startDate);
      if (endDate) query.createdAt.$lte = new Date(endDate);
    }

    const registrations = await Citizen.aggregate([
      { $match: query },
      {
        $group: {
          _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } },
          count: { $sum: 1 }
        }
      },
      { $sort: { _id: 1 } }
    ]);

    return registrations;
  }

  /**
   * Get user activity report
   */
  static async getUserActivityReport() {
    const activities = await Activity.aggregate([
      {
        $group: {
          _id: '$userId',
          count: { $sum: 1 },
          lastActivity: { $max: '$createdAt' }
        }
      },
      {
        $lookup: {
          from: 'users',
          localField: '_id',
          foreignField: '_id',
          as: 'user'
        }
      },
      { $unwind: '$user' },
      { $sort: { count: -1 } }
    ]);

    return activities;
  }

  /**
   * Get summary report
   */
  static async getSummaryReport() {
    const [citizens, users, activities] = await Promise.all([
      Citizen.countDocuments({ deletedAt: null }),
      User.countDocuments({ deletedAt: null }),
      Activity.countDocuments()
    ]);

    return {
      totalCitizens: citizens,
      totalUsers: users,
      totalActivities: activities
    };
  }
}

module.exports = ReportService;
