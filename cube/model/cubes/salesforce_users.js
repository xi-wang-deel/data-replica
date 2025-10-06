cube('SalesforceUsers', {
  sql_table: 'DBT_SALES_SCORECARD.SCORECARD_SALESFORCE_USERS',

  // Cube.js context is used to handle dynamic user attributes like in Looker
  dimensions: {
    userId: {
      sql: '"USER_ID"',
      primary_key: true,
      type: 'string',
      title: 'User ID',
      description: 'Identifier of an internal user on Salesforce',
      meta: {
        format: 'id',
      },
    },

    managerId: {
      sql: '"MANAGER_ID"',
      type: 'string',
      title: 'Manager ID',
      description: 'ID of the user\'s manager',
      meta: {
        format: 'id',
      },
    },

    name: {
      sql: '"NAME"',
      type: 'string',
      title: 'Name',
      description: 'Name of the user',
    },

    email: {
      sql: '"EMAIL"',
      type: 'string',
      title: 'Email',
      description: 'The user\'s Deel email address',
    },

    title: {
      sql: '"TITLE"',
      type: 'string',
      title: 'Title',
      description: 'The user\'s title',
    },

    country: {
      sql: '"COUNTRY"',
      type: 'string',
      title: 'Country',
      description: 'Country where the user is based',
    },

    region: {
      sql: '"REGION"',
      type: 'string',
      title: 'Region',
      description: 'The sales region the user is supporting',
    },

    subRegion: {
      sql: '"SUB_REGION"',
      type: 'string',
      title: 'Sub-Region',
      description: 'Sales subregion the user is supporting',
    },

    regionTier: {
      sql: '"REGION_TIER"',
      type: 'string',
      title: 'Region Tier',
      description: 'Tier of the user\'s region',
    },

    deelDepartment: {
      sql: '"DEEL_DEPARTMENT"',
      type: 'string',
      title: 'Deel Department',
      description: 'Internal department of the user',
    },

    subDepartment: {
      sql: '"SUB_DEPARTMENT"',
      type: 'string',
      title: 'Sub-Department',
      description: 'The user\'s sub-department',
    },

    segment: {
      sql: '"SEGMENT"',
      type: 'string',
      title: 'Segment',
      description: `Segment the user is supporting, mapped to SMB / MM / ENT. 
      In case of multiple segments specified "no_business_unit_attributed" will be used`,
    },

    segmentDetailed: {
      sql: '"SEGMENT_DETAILED"',
      type: 'string',
      title: 'Segment (Detailed)',
      description: `Original value of the user_sales_segment_c field in Salesforce
      (for alignment 'segment' applies mapping to SMB / MM / ENT)`,
    },

    salesRole: {
      sql: '"SALES_ROLE"',
      type: 'string',
      title: 'Sales Role',
      description: `Mapping of different versions of roles to current sales teams (e.g.
      Account Executive > AE). Based on info from @Mario Benitez, long term we
      want to get this from Salesforce directly`,
    },

    managementEmailRoute: {
      sql: '"ACCESS_EMAIL_ROUTE"',
      type: 'string',
      title: 'Management Email Route',
      description: 'list of emails in the management level of the user',
    },

    salesLead: {
      sql: '"SALES_LEAD"',
      type: 'string',
      title: 'Sales Lead',
      description: 'Sales lead of the user\'s team',
    },

    manager: {
      sql: '"MANAGER"',
      type: 'string',
      title: 'Manager',
      description: `Deprecated field for manager, mixes IDs and names. TODO: Clean up
      Looker content depending on this field and delete`,
    },

    role: {
      sql: '"ROLE"',
      type: 'string',
      title: 'Role',
      description: 'The user\'s role in Deel',
    },

    seniorityLevel: {
      sql: '"SENIORITY_LEVEL"',
      type: 'string',
      title: 'Seniority Level',
      description: 'The user\'s seniority level',
    },

    products: {
      sql: '"PRODUCTS"',
      type: 'string',
      title: 'Products',
      description: 'List of Products the user is supporting',
    },

    department: {
      sql: '"DEPARTMENT"',
      type: 'string',
      title: 'Department',
      description: 'Internal department of the user',
    },

    userTimezone: {
      sql: '"USER_TIMEZONE"',
      type: 'string',
      title: 'User Timezone',
      description: 'User\'s time zone, e.g. "America/Los_Angeles"',
    },

    hoursToUtc: {
      sql: '"HOURS_TO_UTC"',
      type: 'number',
      title: 'Hours to UTC',
      description: 'Time diff in hours from a user\'s time zone and UTC (e.g. -7 for "America/Los_Angeles")',
    },

    isManager: {
      sql: '"IS_MANAGER"',
      type: 'boolean',
      title: 'Is Manager',
      description: 'True if the user is currently a people manager',
    },

    isCurrentlyActive: {
      sql: '"IS_CURRENTLY_ACTIVE"',
      type: 'boolean',
      title: 'Is Currently Active',
      description: `True if the user is currently employed at Deel (for analysis of old
      cohorts we include past employees as well in our datasets)`,
    },

    isIntegration: {
      sql: '"IS_INTEGRATION"',
      type: 'boolean',
      title: 'Is Integration',
      description: 'Whether the user is an integration user',
    },

    userCreatedAt: {
      sql: '"USER_CREATED_AT"',
      type: 'time',
      title: 'User Created At',
      description: 'Time when the user was created',
    },

    userLastModifiedAt: {
      sql: '"USER_LAST_MODIFIED_AT"',
      type: 'time',
      title: 'User Last Modified At',
      description: 'Time when the user was last modified in Salesforce',
    },

    managerName: {
      sql: '"MANAGER_NAME"',
      type: 'string',
      title: 'Manager Name',
      description: 'The name of the user\'s manager',
    },

    cohort: {
      sql: `
        concat(
          case when ${region} = 'AMS' then 'NAM'
          when ${subRegion} = 'NAM' then ${subRegion}
          when ${subRegion} ='UKI' and ${segment}='SMB' then 'EMEA-UKI'
          else ${region} end,'-',
          case when ${subRegion} = 'NAM' AND ${subSegment} ilike '%smb%' then ${subSegment} else ${segment} end ,'-',
          ${salesRole}
        )
      `,
      type: 'string',
      title: 'Cohort',
    },

    avgDealSizeTarget: {
      sql: `
        Case
        when ${cohort} = 'EMEA-SMB-AE' then 2597
        when ${cohort} = 'NAM-SMB2-GWC' then 8229
        when ${cohort} = 'EMEA-MM-AE' then 12756
        when ${cohort} = 'NAM-MM-AE' then 11013
        when ${cohort} = 'NAM-ENT-AE' then 21170
        when ${cohort} = 'NAM-SMB2-AE' then 4392
        when ${cohort} = 'NAM-SMB1-AE' then 1435
        when ${cohort} = 'EMEA-ENT-AE' then 39350
        when ${cohort} = 'EMEA-UKI-SMB-AE' then 5223
        when ${cohort} = 'EMEA-SMB-GWC' then 15907
        when ${cohort} = 'APAC-SMB-AE' then 8436
        when ${cohort} = 'LATAM-SMB-AE' then 5260
        when ${cohort} = 'NAM-MM-GWC' then 61962
        when ${cohort} = 'APAC-ENT-AE' then 29556
        when ${cohort} = 'EMEA-UKI-SMB-GWC' then 34565
        when ${cohort} = 'APAC-MM-AE' then 22267
        when ${cohort} = 'LATAM-SMB-GWC' then 19655
        when ${cohort} = 'LATAM-MM-AE' then 36271
        when ${cohort} = 'EMEA-MM-GWC' then 31751
        when ${cohort} = 'LATAM-ENT-AE' then 123250
        when ${cohort} = 'LATAM-MM-GWC' then 153434
        when ${cohort} = 'APAC-SMB-GWC' then 69283
        when ${cohort} = 'APAC-MM-GWC' then 97536
        end
      `,
      type: 'number',
      title: 'Avg Deal Size Target',
      meta: { groupLabel: 'Targets' },
    },

    avgSalesCycleTarget: {
      sql: `
        Case
        when ${cohort} = 'EMEA-SMB-AE' then 45
        when ${cohort} = 'NAM-SMB2-GWC' then 44
        when ${cohort} = 'EMEA-MM-AE' then 98
        when ${cohort} = 'NAM-MM-AE' then 71
        when ${cohort} = 'NAM-ENT-AE' then 86
        when ${cohort} = 'NAM-SMB2-AE' then 51
        when ${cohort} = 'NAM-SMB1-AE' then 41
        when ${cohort} = 'EMEA-ENT-AE' then 117
        when ${cohort} = 'EMEA-UKI-SMB-AE' then 40
        when ${cohort} = 'EMEA-SMB-GWC' then 35
        when ${cohort} = 'APAC-SMB-AE' then 41
        when ${cohort} = 'LATAM-SMB-AE' then 45
        when ${cohort} = 'NAM-MM-GWC' then 68
        when ${cohort} = 'APAC-ENT-AE' then 86
        when ${cohort} = 'EMEA-UKI-SMB-GWC' then 35
        when ${cohort} = 'APAC-MM-AE' then 70
        when ${cohort} = 'LATAM-SMB-GWC' then 32
        when ${cohort} = 'LATAM-MM-AE' then 56
        when ${cohort} = 'EMEA-MM-GWC' then 44
        when ${cohort} = 'LATAM-ENT-AE' then 84
        when ${cohort} = 'LATAM-MM-GWC' then 47
        when ${cohort} = 'APAC-SMB-GWC' then 50
        when ${cohort} = 'APAC-MM-GWC' then 33
        end
      `,
      type: 'number',
      title: 'Avg Sales Cycle Target',
      meta: { groupLabel: 'Targets' },
    },

    winRateTarget: {
      sql: `
        Case
        when ${cohort} = 'EMEA-SMB-AE' then 0.36
        when ${cohort} = 'NAM-SMB2-GWC' then 0.37
        when ${cohort} = 'EMEA-MM-AE' then 0.32
        when ${cohort} = 'NAM-MM-AE' then 0.34
        when ${cohort} = 'NAM-ENT-AE' then 0.24
        when ${cohort} = 'NAM-SMB2-AE' then 0.4
        when ${cohort} = 'NAM-SMB1-AE' then 0.53
        when ${cohort} = 'EMEA-ENT-AE' then 0.41
        when ${cohort} = 'EMEA-UKI-SMB-AE' then 0.37
        when ${cohort} = 'EMEA-SMB-GWC' then 0.45
        when ${cohort} = 'APAC-SMB-AE' then 0.28
        when ${cohort} = 'LATAM-SMB-AE' then 0.38
        when ${cohort} = 'NAM-MM-GWC' then 0.39
        when ${cohort} = 'APAC-ENT-AE' then 0.3
        when ${cohort} = 'EMEA-UKI-SMB-GWC' then 0.43
        when ${cohort} = 'APAC-MM-AE' then 0.44
        when ${cohort} = 'LATAM-SMB-GWC' then 0.59
        when ${cohort} = 'LATAM-MM-AE' then 0.2
        when ${cohort} = 'EMEA-MM-GWC' then 0.75
        when ${cohort} = 'LATAM-ENT-AE' then 0.33
        when ${cohort} = 'LATAM-MM-GWC' then 0.49
        when ${cohort} = 'APAC-SMB-GWC' then 0.43
        when ${cohort} = 'APAC-MM-GWC' then 0.76
        end
      `,
      type: 'number',
      title: 'Win Rate Target',
      meta: { groupLabel: 'Targets' },
    },

    arrGeneratedTarget: {
      sql: `
        Case
        when ${cohort} = 'EMEA-SMB-AE' then 32079
        when ${cohort} = 'NAM-SMB2-GWC' then 298656
        when ${cohort} = 'EMEA-MM-AE' then 134253
        when ${cohort} = 'NAM-MM-AE' then 52752
        when ${cohort} = 'NAM-ENT-AE' then 94499
        when ${cohort} = 'NAM-SMB2-AE' then 64075
        when ${cohort} = 'NAM-SMB1-AE' then 9186
        when ${cohort} = 'EMEA-ENT-AE' then 321470
        when ${cohort} = 'EMEA-UKI-SMB-AE' then 61701
        when ${cohort} = 'EMEA-SMB-GWC' then 270461
        when ${cohort} = 'APAC-SMB-AE' then 51863
        when ${cohort} = 'LATAM-SMB-AE' then 40784
        when ${cohort} = 'NAM-MM-GWC' then 624277
        when ${cohort} = 'APAC-ENT-AE' then 122451
        when ${cohort} = 'EMEA-UKI-SMB-GWC' then 270963
        when ${cohort} = 'APAC-MM-AE' then 106266
        when ${cohort} = 'LATAM-SMB-GWC' then 278614
        when ${cohort} = 'LATAM-MM-AE' then 50468
        when ${cohort} = 'EMEA-MM-GWC' then 551788
        when ${cohort} = 'LATAM-ENT-AE' then 72007
        when ${cohort} = 'LATAM-MM-GWC' then 427673
        when ${cohort} = 'APAC-SMB-GWC' then 289440
        when ${cohort} = 'APAC-MM-GWC' then 504428
        end
      `,
      type: 'number',
      title: 'ARR Generated Target',
      meta: { groupLabel: 'Targets' },
    },

    sqoCreatedTarget: {
      sql: `
        Case
        when ${cohort} = 'EMEA-SMB-AE' then 3
        when ${cohort} = 'NAM-SMB2-GWC' then 17
        when ${cohort} = 'EMEA-MM-AE' then 3
        when ${cohort} = 'NAM-MM-AE' then 2
        when ${cohort} = 'NAM-ENT-AE' then 2
        when ${cohort} = 'NAM-SMB2-AE' then 5
        when ${cohort} = 'NAM-SMB1-AE' then 3
        when ${cohort} = 'EMEA-ENT-AE' then 3
        when ${cohort} = 'EMEA-UKI-SMB-AE' then 5
        when ${cohort} = 'EMEA-SMB-GWC' then 15
        when ${cohort} = 'APAC-SMB-AE' then 5
        when ${cohort} = 'LATAM-SMB-AE' then 6
        when ${cohort} = 'NAM-MM-GWC' then 12
        when ${cohort} = 'APAC-ENT-AE' then 5
        when ${cohort} = 'EMEA-UKI-SMB-GWC' then 15
        when ${cohort} = 'APAC-MM-AE' then 5
        when ${cohort} = 'LATAM-SMB-GWC' then 24
        when ${cohort} = 'LATAM-MM-AE' then 3
        when ${cohort} = 'EMEA-MM-GWC' then 20
        when ${cohort} = 'LATAM-ENT-AE' then 5
        when ${cohort} = 'LATAM-MM-GWC' then 14
        when ${cohort} = 'APAC-SMB-GWC' then 17
        when ${cohort} = 'APAC-MM-GWC' then 15
        end
      `,
      type: 'number',
      title: 'SQO Created Target',
      meta: { groupLabel: 'Targets' },
    },

    multiProductTarget: {
      sql: `
        Case
        when ${cohort} = 'EMEA-SMB-AE' then 0.12
        when ${cohort} = 'NAM-SMB2-AE' then 0.12
        when ${cohort} = 'NAM-SMB1-AE' then 0.12
        when ${cohort} = 'EMEA-UKI-SMB-AE' then 0.12
        when ${cohort} = 'APAC-SMB-AE' then 0.12
        when ${cohort} = 'LATAM-SMB-AE' then 0.12
        when ${cohort} = 'EMEA-MM-AE' then 0.23
        when ${cohort} = 'NAM-MM-AE' then 0.23
        when ${cohort} = 'APAC-MM-AE' then 0.23
        when ${cohort} = 'LATAM-MM-AE' then 0.23
        when ${cohort} = 'NAM-ENT-AE' then 0.25
        when ${cohort} = 'LATAM-ENT-AE' then 0.25
        when ${cohort} = 'EMEA-ENT-AE' then 0.25
        when ${cohort} = 'APAC-ENT-AE' then 0.25
        when ${cohort} = 'NAM-SMB2-GWC' then 0.25
        when ${cohort} = 'EMEA-SMB-GWC' then 0.25
        when ${cohort} = 'NAM-MM-GWC' then 0.25
        when ${cohort} = 'EMEA-UKI-SMB-GWC' then 0.25
        when ${cohort} = 'LATAM-SMB-GWC' then 0.25
        when ${cohort} = 'EMEA-MM-GWC' then 0.25
        when ${cohort} = 'LATAM-MM-GWC' then 0.25
        when ${cohort} = 'APAC-SMB-GWC' then 0.25
        when ${cohort} = 'APAC-MM-GWC' then 0.25
        end
      `,
      type: 'number',
      title: 'Multi Product Target',
      meta: { groupLabel: 'Targets' },
    },

    subSegment: {
      sql: '"SUB_SEGMENT"',
      type: 'string',
      title: 'Sub Segment',
      description: 'SMB1 and SMB2',
    },
    //
    // userHasAccess: {
    //   sql: `
    //     case when ${managementEmailRoute} like concat('%',${CUBE.context().omni_attributes.omni_user_name},'%') then true
    //     when ${CUBE.context().omni_attributes.omni_user_name} in ('nico.hahn@deel.com','nicolas.schindler@deel.com') and ${accessEmailRoute} like '%nico.hahn@deel.com%' or ${accessEmailRoute} like '%nicolas.schindler@deel.com%' then true
    //     when ${CUBE.context().omni_attributes.omni_user_name} in ('Hunter Hedman','Miguel Chambel','miguel.chambel@deel.com','gediminas.bernotas@deel.com','hunter.hedman@deel.com','mark.hancock@deel.com','ben.caplan@deel.com','inessa.wu@deel.com','herschell.briscoe@deel.com','verina.cornelia@deel.com','paola.quiroga@deel.com','andy.ahluwalia@deel.com','mel.rosilio@deel.com','carlos.sangillao@deel.com') then true
    //     when ${CUBE.context().omni_attributes.omni_user_name} in ('miguel.chambel@deel.com','Miguel Chambel','juliano.garcia@deel.com') and ${accessEmailRoute} like '%jananthan.siva@deel.com%' then true else false end
    //   `,
    //   type: 'boolean',
    //   title: 'User Has Access',
    // },

    roleGroup: {
      sql: '"ROLE_GROUP"',
      type: 'string',
      title: 'Role Group',
      description: 'Group classification of the user s role',
    },

    hrisProfileId: {
      sql: '"HRIS_PROFILE_ID"',
      type: 'string',
      title: 'HRIS Profile ID',
      description: 'Human Resources Information System profile ID',
      meta: {
        format: 'id',
      },
    },

    managerEmail: {
      sql: '"MANAGER_EMAIL"',
      type: 'string',
      title: 'Manager Email',
      description: 'The Deel internal email address of the user\'s manager',
    },

    accessEmailRoute: {
      sql: '"ACCESS_EMAIL_ROUTE"',
      type: 'string',
      title: 'Access Email Route',
      description: 'Email route for access permissions',
    },
  },

  measures: {
    count: {
      sql: 'user_Id',
      type: 'count',
    },

    winRateTargetMax: {
      sql: `${winRateTarget}`,
      type: 'max',
    },
/*
    winRatePerformance: {
      sql: `
        CASE WHEN ${winRateTargetMax} = 0 THEN NULL
        ELSE COALESCE(${SalesforceOpportunities.winRatio}, 0) /
        ${winRateTargetMax} END
      `,
      type: 'number',
      title: 'Win Rate Performance',
    },
*/
    nameCountDistinct: {
      sql: `${name}`,
      type: 'count_distinct',
    },

    avgDealSizeTargetValue: {
      sql: `${avgDealSizeTarget}`,
      type: 'avg',
    },

    sqoCreatedTargetValue: {
      sql: `${sqoCreatedTarget}`,
      type: 'sum',
    },

    arrGeneratedTargetValue: {
      sql: `${arrGeneratedTarget}`,
      type: 'sum',
    },

    winRateTargetValue: {
      sql: `${winRateTarget}`,
      type: 'avg',
    },

    avgSalesCycleTargetValue: {
      sql: `${avgSalesCycleTarget}`,
      type: 'avg',
    },

    multiProductTargetValue: {
      sql: `${multiProductTarget}`,
      type: 'avg',
    },

    closeRatePercentRank_grouped: {
      sql: `PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY ${SalesforceOpportunities.winRatio} desc)`,
      type: `number`
    },
  },
});