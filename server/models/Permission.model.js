/**
 * Permission Model - MongoDB Schema
 * Represents system permissions
 */

const mongoose = require('mongoose');

const permissionSchema = new mongoose.Schema({
  code: {
    type: String,
    required: [true, 'Permission code is required'],
    unique: true,
    uppercase: true,
    trim: true
  },
  name: {
    type: String,
    required: [true, 'Permission name is required'],
    trim: true
  },
  description: {
    type: String,
    trim: true,
    maxlength: [255, 'Description cannot exceed 255 characters']
  }
}, {
  timestamps: true,
  collection: 'permissions'
});

// Indexes
// permissionSchema.index({ code: 1 }, { unique: true });

const Permission = mongoose.model('Permission', permissionSchema);

module.exports = Permission;
