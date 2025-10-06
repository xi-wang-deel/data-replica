cube('CihBookOfBusiness', {
  sql_table: 'dbt_client_intelligence_hub.cih_organizations_overview',

  dimensions: {
    id: {
      sql: '"ACCOUNT_ID"',
      type: 'string',
      title: 'SFDC URL'
    },

    accountType: {
      sql: '"ACCOUNT_TYPE"',
      type: 'string',
      description: 'Type of account classification',
    },

    organizationId: {
      sql: '"ORGANIZATION_ID"',
      type: 'string',
      description: 'Unique identifier for the organization',
    },

    accountName: {
      sql: '"ORGANIZATION_NAME"',
      type: 'string',
      description: 'Name of the account/organization'
    },
/*
    aeTerritoryDesignationC: {
      sql: '"AE_TERRITORY_DESIGNATION_C"',
      type: 'string',
      description: 'Account Executive territory designation',
    },

    revOpsTerritoryNameC: {
      sql: '"REV_OPS_TERRITORY_NAME_C"',
      type: 'string',
      description: 'Revenue Operations territory name',
    },
*/
    ownerName: {
      sql: '"ACCOUNT_OWNER"',
      type: 'string',
      description: 'Name of the account owner',
    },

    countryIso2Enriched: {
      sql: '"HQ_COUNTRY_ISO_2_ENRICHED"',
      type: 'string',
      description: 'Two-letter ISO country code for the organization',
    },

    regionEnriched: {
      sql: '"REGION_ENRICHED"',
      type: 'string',
      description: 'Geographic region of the organization',
    },

    subRegionEnriched: {
      sql: '"SUB_REGION_ENRICHED"',
      type: 'string',
      description: 'Sub-region classification of the organization',
    },

    segmentEnriched: {
      sql: '"SEGMENT_ENRICHED"',
      type: 'string',
      description: 'Business segment classification (SMB, MM, ENT)',
    },

    numEmployeesEnriched: {
      sql: '"NUM_EMPLOYEES_ENRICHED"',
      type: 'number',
      description: 'Number of employees in the organization',
    },

    urlCih: {
      sql: `case when ${organizationId} is not null then 'CIH link' else null end`,
      type: 'string',
      title: 'Client Intelligence Hub',
      description: 'Link to Client Intelligence Hub for the organization',
    },

    last6MonthsRevenue: {
      sql: '"SAAS_REVENUE_LAST_6_MONTHS"',
      type: 'number',
      description: 'Total revenue generated in the last 6 months',
    },

    lastMonthRevenue: {
      sql: '"SAAS_REVENUE_LAST_MONTH"',
      type: 'number',
      description: 'Revenue generated in the last month',
    },

/*
    firstPaymentDate: {
      sql: '"FIRST_PAYMENT_DATE"',
      type: 'time',
      description: 'Date of the first payment received from the organization',
    },
*/
    renewalMonth: {
      sql: '"RENEWAL_MONTH"',
      type: 'time',
      description: 'Month when the contract is up for renewal',
    },

    daysSinceLastActivity: {
      sql: 'datediff(day,"LAST_ACTIVITY_AT",current_date)',
      type: 'number',
      description: 'Number of days since the last recorded activity',
    },

    productList: {
      sql: '"ACTIVE_PRODUCT_LIST"',
      type: 'string',
      description: 'List of products with revenue last month',
    },
/*
    revenueFirstMonth: {
      sql: '"FIRST_SAAS_REVENUE_DATE"',
      type: 'number',
      description: 'Revenue generated in the first month of the relationship',
    },
*/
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
      description: 'Two-letter ISO country code for the organization s headquarters',
    },

    linkedinUrl: {
      sql: '"LINKEDIN_URL"',
      type: 'string',
      description: 'LinkedIn URL of the organization',
    },

    openOpps: {
      sql: '"OPEN_OPPORTUNITIES"',
      type: 'number',
      description: 'Number of open opportunities for the organization',
    },
/*
    saasRevenueActivityType: {
      sql: '"SAAS_REVENUE_ACTIVITY_TYPE"',
      type: 'string',
      description: 'Type of SaaS revenue activity (e.g., at_risk, growing)',
    },
*/
/*
    clientEngagementStatus: {
      sql: '"CLIENT_ENGAGEMENT_STATUS"',
      type: 'string',
      description: 'Current engagement status of the client',
    },
*/
    isGoldenOrganization: {
      sql: '"IS_GOLDEN_ORGANIZATION"',
      type: 'boolean',
      description: 'Whether the organization is classified as a golden organization',
    },
/*
    numSaasGeneratingPrimaryProducts: {
      sql: '"NUM_SAAS_GENERATING_PRIMARY_PRODUCTS"',
      type: 'number',
      description: 'Number of primary SaaS products generating revenue',
    },
*/
    overdueInvoicesCount: {
      sql: '"OVERDUE_INVOICES"',
      type: 'number',
      description: 'Number of overdue invoices for the organization',
    },

    openEscalations: {
      sql: '"OPEN_ESCALATIONS"',
      type: 'number',
      description: 'Number of open escalations for the organization',
    },
/*
    CurrentUser: {
      sql: `${CUBE.context().currentUserEmail}`,
      type: 'string'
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
/*
    logo: {
      sql: '"LOGO"',
      type: 'string',
      description: 'URL or reference to the organization\'s logo',
    },
*/
    csm: {
      sql: '"CSM"',
      type: 'string',
      description: 'Customer Success Manager assigned to the organization',
    },
/*
    accountNotes: {
      sql: '"ACCOUNT_NOTES"',
      type: 'string',
      description: 'Notes and comments about the account',
    },
*/
    numberOfLocations: {
      sql: '"NUMBER_OF_LOCATIONS_ENRICHED"',
      type: 'number',
      description: 'Number of physical locations for the organization',
    },

    employeeGrowth1Year: {
      sql: '"EMPLOYEE_GROWTH_1_YEAR_ENRICHED"',
      type: 'number',
      description: 'Employee growth percentage over the last year',
    },

    industry: {
      sql: '"ACCOUNT_INDUSTRY"',
      type: 'string',
      description: 'Industry classification of the organization',
    },

    lastFundingDate: {
      sql: '"LATEST_FUNDING_DATE_ENRICHED"',
      type: 'time',
      description: 'Date of the most recent funding round',
    },

    lastFunding: {
      sql: '"LATEST_FUNDING_AMOUNT_ENRICHED"',
      type: 'number',
      description: 'Amount of the most recent funding round',
    },

    annualRevenue: {
      sql: '"ANNUAL_REVENUE_ENRICHED"',
      type: 'number',
      description: 'Annual revenue of the organization',
    },

    revChangeLast6Months: {
      sql: ' "SAAS_REVENUE_LAST_MONTH" - "SAAS_REVENUE_6_MONTHS_AGO"',
      type: 'number',
      description: 'Revenue change percentage over the last 6 months',
    },

    monthsAsCustomer: {
      sql: 'datediff(month,"FIRST_SAAS_REVENUE_DATE",current_date)',
      type: 'number',
      description: 'Number of months the organization has been a customer',
    },

    monthsToRenew: {
      sql: 'datediff(month,current_date,"RENEWAL_MONTH")',
      type: 'number',
      description: 'Number of months until contract renewal',
    },
/*
    activitiesLast90Days: {
      sql: '"ACTIVITIES_LAST_90_DAYS"',
      type: 'number',
      description: 'Number of activities recorded in the last 90 days',
    },
*/
    cwOppsLast90Days: {
      sql: '"WON_OPPORTUNITIES_LAST_90_DAYS"',
      type: 'number',
      description: 'Number of Closed Won opportunities in the last 90 days',
    },

    productList6Months: {
      sql: '"ACTIVE_PRODUCT_LIST_6_MONTHS_AGO"',
      type: 'string',
      description: 'List of products with revenue in the last 6 months',
    },

    productIncrease6Months: {
      sql: 'ARRAY_SIZE(ACTIVE_PRODUCT_LIST) - ARRAY_SIZE(ACTIVE_PRODUCT_LIST_6_MONTHS_AGO)',
      type: 'number',
      description: 'Number of products added in the last 6 months',
    },

    churnSubReasonCurrent: {
      sql: '"CHURNED_SUB_REASON"',
      type: 'string',
      description: 'Current detailed reason for churn risk',
    },
/*
    recordedMeetings: {
      sql: '"RECORDED_MEETINGS"',
      type: 'number',
      description: 'Number of recorded meetings with the organization',
    },

    recordedCalls: {
      sql: '"RECORDED_CALLS"',
      type: 'number',
      description: 'Number of recorded calls with the organization',
    },

    totalEmailsDelivered: {
      sql: '"TOTAL_EMAILS_DELIVERED"',
      type: 'number',
      description: 'Total number of emails delivered to the organization',
    },
*/
    accountAccessEmailChain: {
      sql: '"ACCOUNT_ACCESS_EMAIL_CHAIN"',
      type: 'string',
      description: 'Email chain of users with access to the account',
    },

    countFixedContractsActive: {
      sql: '"COUNT_FIXED_CONTRACTS_ACTIVE"',
      type: 'number',
      description: 'Number of active fixed contracts',
    },

    countEorContractsActive: {
      sql: '"COUNT_EOR_CONTRACTS_ACTIVE"',
      type: 'number',
      description: 'Number of active EOR (Employer of Record) contracts',
    },

    countCorContractsActive: {
      sql: '"COUNT_COR_CONTRACTS_ACTIVE"',
      type: 'number',
      description: 'Number of active COR (Contractor) contracts',
    },

    countGpContractsActive: {
      sql: '"COUNT_GP_CONTRACTS_ACTIVE"',
      type: 'number',
      description: 'Number of active GP (Global Payroll) contracts',
    },

    countUspContractsActive: {
      sql: '"COUNT_USP_CONTRACTS_ACTIVE"',
      type: 'number',
      description: 'Number of active USP (US Payroll) contracts',
    },

    countPeoContractsActive: {
      sql: '"COUNT_PEO_CONTRACTS_ACTIVE"',
      type: 'number',
      description: 'Number of active PEO (Professional Employer Organization) contracts',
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

    AccountScore: {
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
      sql: 'ARRAY_SIZE("ACTIVE_PRODUCT_LIST")',
      type: 'number',
      description: 'Total active products with revenue in the last two months',
    },

    totalEscalations: {
      sql: '"TOTAL_ESCALATIONS"',
      type: 'number',
      description: 'Total number of escalations for the organization',
    },
/*
    sugerAwsScore: {
      sql: '"SUGER_AWS_SCORE"',
      type: 'number',
      description: 'SUGER AWS score for the organization',
    },

    sugerAwsSpendScore: {
      sql: '"SUGER_AWS_SPEND_SCORE"',
      type: 'number',
      description: 'SUGER AWS spend score for the organization',
    },
  */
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
/*
    atRiskOrgs: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs At Risk',
      filters: [{
        sql: `${saasRevenueActivityType} = 'at_risk'`,
      }],
    },
*/
    orgs_with_open_escalations: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Open Escalations',
      
      filters: [{
        sql: `${openEscalations} > 0`,
      }],
    },

    opps_with_overdue_invoices: {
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

    orgs_with_opps_won: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with CW Opps in 90 Days',
      
      filters: [{
        sql: `${cwOppsLast90Days} > 0`,
      }],
    },
/*
    orgs_with_calls_email: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Call/Email in 90 Days',
      
      filters: [{
        sql: `${activitiesLast90Days} > 0`,
      }],
    },
*/
    organizationIdCountDistinct1: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs',
      
    },

    orgs_with_open_opps: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Open Opps',
      
      filters: [{
        sql: `${openOpps} > 0`,
      }],
    },
/*
    recordedCallsSum: {
      sql: `${recordedCalls}`,
      type: 'sum',
    },

    orgsWith_Calls: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Calls in last 90d',
      
      filters: [{
        sql: `${recordedCalls} > 0`,
      }],
    },

    orgsWith_Meetings: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Meetings in last 90d',
      
      filters: [{
        sql: `${recordedMeetings} > 0`,
      }],
    },

    orgsWith_Emails: {
      sql: `${organizationId}`,
      type: 'count_distinct',
      title: '# Orgs with Emails in last 90d',
      
      filters: [{
        sql: `${totalEmailsDelivered} > 0`,
      }],
    },
    */
  },
});