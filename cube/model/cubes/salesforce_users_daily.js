cube('SalesforceUsersDaily', {
  sql_table: 'DBT_SALES_SCORECARD.SCORECARD_SALESFORCE_USERS_DAILY',

  dimensions: {
    userDateId: {
      sql: '"USER_DATE_ID"',
      type: 'string',
      primaryKey: true,
      description: 'Unique identifier for the user-date combination',
      meta: {
        format: 'id',
      },
    },

    userId: {
      sql: '"USER_ID"',
      type: 'string',
      description: 'Identifier of an internal user on Salesforce',
      meta: {
        format: 'id',
      },
    },

    managerId: {
      sql: '"MANAGER_ID"',
      type: 'string',
      description: 'ID of the user\'s manager',
      meta: {
        format: 'id',
      },
    },

    name: {
      sql: '"NAME"',
      type: 'string',
      description: 'Name of the user',
    },

    email: {
      sql: '"EMAIL"',
      type: 'string',
      description: 'The user\'s Deel email address',
    },

    title: {
      sql: '"TITLE"',
      type: 'string',
      description: 'The user\'s title',
    },

    country: {
      sql: '"COUNTRY"',
      type: 'string',
      description: 'Country where the user is based',
    },

    region: {
      sql: '"REGION"',
      type: 'string',
      description: 'The sales region the user is supporting',
    },

    subRegion: {
      sql: '"SUB_REGION"',
      type: 'string',
      description: 'Sales subregion the user is supporting',
    },

    regionTier: {
      sql: '"REGION_TIER"',
      type: 'string',
      description: 'Tier of the user\'s region',
    },

    deelDepartment: {
      sql: '"DEEL_DEPARTMENT"',
      type: 'string',
      description: 'Internal department of the user',
    },

    subDepartment: {
      sql: '"SUB_DEPARTMENT"',
      type: 'string',
      description: 'The user\'s sub-department',
    },

    segmentDetailed: {
      sql: '"SEGMENT_DETAILED"',
      type: 'string',
      description: `Original value of the user_sales_segment_c field in Salesforce
      (for alignment 'segment' applies mapping to SMB / MM / ENT)`,
    },

    segment: {
      sql: '"SEGMENT"',
      type: 'string',
      description: `Segment the user is supporting, mapped to SMB / MM / ENT. 
      In case of multiple segments specified "no_business_unit_attributed" will be used`,
    },

    salesRole: {
      sql: '"SALES_ROLE"',
      type: 'string',
      description: `Mapping of different versions of roles to current sales teams (e.g.
      Account Executive > AE).`,
    },

    creditingRole: {
      sql: '"CREDITING_ROLE"',
      type: 'string',
    },

    salesLead: {
      sql: '"SALES_LEAD"',
      type: 'string',
      description: 'Sales lead of the user\'s team',
    },

    manager: {
      sql: '"MANAGER"',
      type: 'string',
      description: 'Deprecated field for manager, mixes IDs and names.',
    },

    role: {
      sql: '"ROLE"',
      type: 'string',
      description: 'The user\'s role in Deel',
    },

    seniorityLevel: {
      sql: '"SENIORITY_LEVEL"',
      type: 'string',
      description: 'The user\'s seniority level',
    },

    products: {
      sql: '"PRODUCTS"',
      type: 'string',
      description: 'List of Products the user is supporting',
    },

    department: {
      sql: '"DEPARTMENT"',
      type: 'string',
      description: 'Internal department of the user',
    },

    userTimezone: {
      sql: '"USER_TIMEZONE"',
      type: 'string',
      description: 'Internal department of the user, e.g. "America/Los_Angeles"',
    },

    hoursToUtc: {
      sql: '"HOURS_TO_UTC"',
      type: 'number',
      description: `Time diff in hours from a user's time zone and UTC
      (e.g. -7 for "America/Los_Angeles")`,
    },

    isManager: {
      sql: '"IS_MANAGER"',
      type: 'boolean',
      description: 'True if the user is currently a people manager',
    },

    isActive: {
      sql: '"IS_ACTIVE"',
      type: 'boolean',
      description: 'Whether the user is currently active',
    },

    isCurrentlyActive: {
      sql: '"IS_CURRENTLY_ACTIVE"',
      type: 'boolean',
      description: `True if the user is currently employed at Deel (for analysis of old
      cohorts we include past employees as well in our datasets)`,
    },

    partitionDate: {
      sql: '"PARTITION_DATE"',
      type: 'time',
      description: `For daily snapshot, at the end of the day when the snapshot was taken.
      Since we take the snapshot at the end of the day, objects created on the
      partition date itself will be included`,
    },

    maxPartitionDate: {
      sql: '"MAX_PARTITION_DATE"',
      type: 'time',
      description: 'Maximum partition date for the user',
    },

    userCreatedAt: {
      sql: '"USER_CREATED_AT"',
      type: 'time',
      description: 'Time when the user was created',
    },

    userLastModifiedAt: {
      sql: '"USER_LAST_MODIFIED_AT"',
      type: 'time',
      description: 'Time when the user was last modified in Salesforce',
    },

    daysSinceStart: {
      sql: `datediff(day, ${userCreatedAt}, ${partitionDate})`,
      type: 'number',
      description: 'Days since the user was created in Salesforce',
    },

    monthsSinceStart: {
      sql: `datediff(month, ${userCreatedAt}, ${partitionDate})`,
      type: 'number',
      description: 'Months since the user was created in Salesforce',
    },

    maxMonthsSinceStart: {
      sql: `datediff(month, ${userCreatedAt}, ${maxPartitionDate})`,
      type: 'number',
      description: 'Max Months since the user was created in Salesforce',
    },

    // todo add parameter for time range selection

    roleGroup: {
      sql: '"ROLE_GROUP"',
      type: 'string',
      description: 'Group classification of the users role',
    },
  },

  measures: {
    count: {
      sql: 'user_date_id',
      type: 'count',
    },

    userIdCountDistinct: {
      sql: 'user_id',
      type: 'count_distinct',
      title: 'User ID Count Distinct',
      meta: {
        format: 'id',
      },
    },

    monthsSinceStartMax: {
      sql: `${monthsSinceStart}`,
      type: 'max',
    },

    numberOfMonths: {
      sql: 'partition_date',
      type: 'count_distinct',
      title: 'Number of Months',
      meta: {
        format: 'number',
      },
    },

    partitionDateDateMax: {
      sql: 'partition_date',
      type: 'max',
    },
  },
});