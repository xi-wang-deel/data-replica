cube('CihBookOfBusiness', {
  sql_table: 'dbt_client_intelligence_hub.cih_organizations_overview',

  dimensions: {
    id: {
      sql: '"ID"',
      type: 'string',
      title: 'SFDC URL'
    },

    accountType: {
      sql: '"ACCOUNT_TYPE"',
      type: 'string',
    },

    organizationId: {
      sql: '"ORGANIZATION_ID"',
      type: 'string',
    },

    accountName: {
      sql: '"ACCOUNT_NAME"',
      type: 'string'
    },

    aeTerritoryDesignationC: {
      sql: '"AE_TERRITORY_DESIGNATION_C"',
      type: 'string',
    },

    revOpsTerritoryNameC: {
      sql: '"REV_OPS_TERRITORY_NAME_C"',
      type: 'string',
    },

    ownerName: {
      sql: '"OWNER_NAME"',
      type: 'string',
    },

    countryIso2Enriched: {
      sql: '"COUNTRY_ISO_2_ENRICHED"',
      type: 'string',
    },

    regionEnriched: {
      sql: '"REGION_ENRICHED"',
      type: 'string',
    },

    subRegionEnriched: {
      sql: '"SUB_REGION_ENRICHED"',
      type: 'string',
    },

    segmentEnriched: {
      sql: '"SEGMENT_ENRICHED"',
      type: 'string',
    },

    numEmployeesEnriched: {
      sql: '"NUM_EMPLOYEES_ENRICHED"',
      type: 'number',
    },

    urlCih: {
      sql: `case when ${organizationId} is not null then 'CIH link' else null end`,
      type: 'string',
      title: 'Client Intelligence Hub',

    },

    last6MonthsRevenue: {
      sql: '"LAST_6_MONTHS_REVENUE"',
      type: 'number',
    },

    lastMonthRevenue: {
      sql: '"LAST_MONTH_REVENUE"',
      type: 'number',
    },

    firstPaymentDate: {
      sql: '"FIRST_PAYMENT_DATE"',
      type: 'time',
    },

    renewalMonth: {
      sql: '"RENEWAL_MONTH"',
      type: 'time',
    },

    daysSinceLastActivity: {
      sql: '"DAYS_SINCE_LAST_ACTIVITY"',
      type: 'number',
    },

    productList: {
      sql: '"PRODUCT_LIST"',
      type: 'string',
      description: 'List of products with revenue last month',
    },

    revenueFirstMonth: {
      sql: '"REVENUE_FIRST_MONTH"',
      type: 'number',
    },
/*
    currentUser: {
      sql: `{{omni_attributes.omni_user_name}}`,
      type: 'string',
      title: 'Current User',
    },
*/
    hqCountryIso2Enriched: {
      sql: '"HQ_COUNTRY_ISO_2_ENRICHED"',
      type: 'string',
    },

    linkedinUrl: {
      sql: '"LINKEDIN_URL"',
      type: 'string',
    },

    openOpps: {
      sql: '"OPEN_OPPS"',
      type: 'number',
    },

    saasRevenueActivityType: {
      sql: '"SAAS_REVENUE_ACTIVITY_TYPE"',
      type: 'string',
    },

    clientEngagementStatus: {
      sql: '"CLIENT_ENGAGEMENT_STATUS"',
      type: 'string',
    },

    isGoldenOrganization: {
      sql: '"IS_GOLDEN_ORGANIZATION"',
      type: 'boolean',
    },

    numSaasGeneratingPrimaryProducts: {
      sql: '"NUM_SAAS_GENERATING_PRIMARY_PRODUCTS"',
      type: 'number',
    },

    overdueInvoicesCount: {
      sql: '"OVERDUE_INVOICES_COUNT"',
      type: 'number',
    },

    openEscalations: {
      sql: '"OPEN_ESCALATIONS"',
      type: 'number',
    },
/*
    rowLvlSecurityCheck: {
      sql: `
        ${rowLvlSecurity} like ('%' || ${currentUser} || '%')
        OR ${accountAccessEmailChain} like ('%' || ${currentUser} || '%')
      `,
      type: 'string',
      title: 'row_lvl_security_check',
    },
*/
    logo: {
      sql: '"LOGO"',
      type: 'string',
    },

    csm: {
      sql: '"CSM"',
      type: 'string',
    },

    accountNotes: {
      sql: '"ACCOUNT_NOTES"',
      type: 'string',
    },

    numberOfLocations: {
      sql: '"NUMBER_OF_LOCATIONS"',
      type: 'number',
    },

    employeeGrowth1Year: {
      sql: '"EMPLOYEE_GROWTH_1_YEAR"',
      type: 'number',
    },

    industry: {
      sql: '"INDUSTRY"',
      type: 'string',
    },

    lastFundingDate: {
      sql: '"LAST_FUNDING_DATE"',
      type: 'time',
    },

    lastFunding: {
      sql: '"LAST_FUNDING"',
      type: 'number',
    },

    annualRevenue: {
      sql: '"ANNUAL_REVENUE"',
      type: 'number',
    },

    revChangeLast6Months: {
      sql: '"REV_CHANGE_LAST_6_MONTHS"',
      type: 'number',
    },

    monthsAsCustomer: {
      sql: '"MONTHS_AS_CUSTOMER"',
      type: 'number',
    },

    monthsToRenew: {
      sql: '"MONTHS_TO_RENEW"',
      type: 'number',
    },

    activitiesLast90Days: {
      sql: '"ACTIVITIES_LAST_90_DAYS"',
      type: 'number',
    },

    cwOppsLast90Days: {
      sql: '"CW_OPPS_LAST_90_DAYS"',
      type: 'number',
    },

    productList6Months: {
      sql: '"PRODUCT_LIST_6_MONTHS"',
      type: 'string',
    },

    productIncrease6Months: {
      sql: '"PRODUCT_INCREASE_6_MONTHS"',
      type: 'number',
    },

    churnSubReasonCurrent: {
      sql: '"CHURN_SUB_REASON_CURRENT"',
      type: 'string',
    },

    recordedMeetings: {
      sql: '"RECORDED_MEETINGS"',
      type: 'number',
    },

    recordedCalls: {
      sql: '"RECORDED_CALLS"',
      type: 'number',
    },

    totalEmailsDelivered: {
      sql: '"TOTAL_EMAILS_DELIVERED"',
      type: 'number',
    },

    accountAccessEmailChain: {
      sql: '"ACCOUNT_ACCESS_EMAIL_CHAIN"',
      type: 'string',
    },

    countFixedContractsActive: {
      sql: '"COUNT_FIXED_CONTRACTS_ACTIVE"',
      type: 'number',
    },

    countEorContractsActive: {
      sql: '"COUNT_EOR_CONTRACTS_ACTIVE"',
      type: 'number',
    },

    countCorContractsActive: {
      sql: '"COUNT_COR_CONTRACTS_ACTIVE"',
      type: 'number',
    },

    countGpContractsActive: {
      sql: '"COUNT_GP_CONTRACTS_ACTIVE"',
      type: 'number',
    },

    countUspContractsActive: {
      sql: '"COUNT_USP_CONTRACTS_ACTIVE"',
      type: 'number',
    },

    countPeoContractsActive: {
      sql: '"COUNT_PEO_CONTRACTS_ACTIVE"',
      type: 'number',
    },

    escalationsScore: {
      sql: `
        CASE WHEN ${openEscalations} = 1 THEN -30 ELSE CASE 
        WHEN ${openEscalations} = 2 THEN -50 ELSE CASE WHEN 
        ${openEscalations} > 2 THEN -100 ELSE 0 END END END
      `,
      type: 'number',
      title: 'Escalations Score',
      meta: { groupLabel: 'Score' },
    },

    productIncreaseScore: {
      sql: `
        CASE WHEN ${productIncrease6Months} > 2 THEN 100
        WHEN ${productIncrease6Months} = 2 THEN 60
        WHEN ${productIncrease6Months} = 1 THEN 30
        WHEN ${productIncrease6Months} = 0 THEN 10
        WHEN ${productIncrease6Months} = -1 THEN 0
        WHEN ${productIncrease6Months} < -1 THEN -100
        ELSE 0 END
      `,
      type: 'number',
      title: 'Product Increase Score',
      meta: { groupLabel: 'Score' },
    },

    revenueIncreaseScore: {
      sql: `
        CASE WHEN ${revChangeLast6Months} > 1 THEN 100
        WHEN ${revChangeLast6Months} between 0.8 and 1 THEN 80
        WHEN ${revChangeLast6Months} between 0.6 and 0.8 THEN 60
        WHEN ${revChangeLast6Months} between 0.4 and 0.6 THEN 40
        WHEN ${revChangeLast6Months} between 0.2 and 0.4 THEN 20
        WHEN ${revChangeLast6Months} between 0.01 and 0.2 THEN 10
        WHEN ${revChangeLast6Months} between 0 and 0.01 THEN 0
        WHEN ${revChangeLast6Months} between -0.2 and 0 THEN -10
        WHEN ${revChangeLast6Months} < -1 THEN -100
        ELSE 0 END
      `,
      type: 'number',
      title: 'Revenue Increase Score',
      meta: { groupLabel: 'Score' },
    },

    employeeCountScore: {
      sql: `
        CASE WHEN ${numEmployeesEnriched} > 2000 THEN 60
        WHEN ${numEmployeesEnriched} between 1001 and 2000 THEN 95
        WHEN ${numEmployeesEnriched} between 501 and 1000 THEN 100
        WHEN ${numEmployeesEnriched} between 201 and 500 THEN 90
        WHEN ${numEmployeesEnriched} between 101 and 200 THEN 50
        WHEN ${numEmployeesEnriched} between 51 and 100 THEN 40
        WHEN ${numEmployeesEnriched} between 21 and 50 THEN 80
        WHEN ${numEmployeesEnriched} between 0 and 20 THEN 40
        ELSE 0 END
      `,
      type: 'number',
      title: 'Employee Count Score',
      meta: { groupLabel: 'Score' },
    },

    revenueIncreaseScoreCopy: {
      sql: `
        ${revenueIncreaseScore} * 0.2
        + ${escalationsScore} * 0.05
        + ${employeeCountScore} * 0.25
        + ${productIncrease6Months} * 0.5
      `,
      type: 'number',
      title: 'Account Growth Score',
      description: `
        This is still being developed. The score goes from 0 to 100.
        Account score based on Revenue growth, Product increase, Number of escalations and Employee Count.
        Product Increase - 50%
        Revenue Increase - 20%
        Employee Size - 25%
        Escalations - 5% (negative contribution)
      `,
      meta: { groupLabel: 'Score' },
    },

    activeProductCount: {
      sql: '"ACTIVE_PRODUCT_COUNT"',
      type: 'number',
      description: 'Total active products with revenue in the last two months',
    },

    totalEscalations: {
      sql: '"TOTAL_ESCALATIONS"',
      type: 'number',
    },

    sugerAwsScore: {
      sql: '"SUGER_AWS_SCORE"',
      type: 'number',
    },

    sugerAwsSpendScore: {
      sql: '"SUGER_AWS_SPEND_SCORE"',
      type: 'number',
    },
  },

  measures: {
    count: {
      sql: 'id',
      type: 'count',
    },

    openOppsSum: {
      sql: '${openOpps}',
      type: 'sum',
    },

    renewalMonthDateMin: {
      sql: 'renewal_month',
      type: 'min',
      filters: [{
        sql: `${renewalMonth} >= now()`,
      }],
    },

    organizationIdCountDistinct: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs Golden Deel',
      filters: [{
        sql: `${isGoldenOrganization} = true`,
      }],
    },

    organizationIdCountDistinctCopy: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs At Risk',
      filters: [{
        sql: `${saasRevenueActivityType} = 'at_risk'`,
      }],
    },

    organizationIdCountDistinctCopyCopy: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Open Escalations',
      
      filters: [{
        sql: `${openEscalations} > 0`,
      }],
    },

    organizationIdCountDistinctCopyCopy1: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Overdue Invoices',
      
      filters: [{
        sql: `${overdueInvoicesCount} > 0`,
      }],
    },

    cwOppsLast90DaysSum: {
      sql: `${cwOppsLast90Days}`,
      type: 'sum',
    },

    organizationIdCountDistinctCopyCopy2: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with CW Opps in 90 Days',
      
      filters: [{
        sql: `${cwOppsLast90Days} > 0`,
      }],
    },

    organizationIdCountDistinctCopyCopy2Copy: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Call/Email in 90 Days',
      
      filters: [{
        sql: `${activitiesLast90Days} > 0`,
      }],
    },

    organizationIdCountDistinct1: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs',
      
    },

    organizationIdCountDistinct1Copy: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Open Opps',
      
      filters: [{
        sql: `${openOpps} > 0`,
      }],
    },

    recordedCallsSum: {
      sql: `${recordedCalls}`,
      type: 'sum',
    },

    organizationIdCountDistinctCopyCopy3: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Calls in last 90d',
      
      filters: [{
        sql: `${recordedCalls} > 0`,
      }],
    },

    organizationIdCountDistinctCopyCopy3Copy: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Meetings in last 90d Copy',
      
      filters: [{
        sql: `${recordedMeetings} > 0`,
      }],
    },

    organizationIdCountDistinctCopyCopy3Copy1: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Emails in last 90d',
      
      filters: [{
        sql: `${totalEmailsDelivered} > 0`,
      }],
    },
  },
});