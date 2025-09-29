cube('OrganizationRetention', {
  sql_table: 'DBT_SALES_SCORECARD.scorecard_retention_organization_monthly',

  dimensions: {
    // IDs
    uniqueKey: {
      sql: '"UNIQUE_KEY"',
      type: 'string',
      primaryKey: true,
      description: 'A unique key for each row.',
    },

    organizationId: {
      sql: '"ORGANIZATION_ID"',
      type: 'string',
      description: 'Unique identifier for the organization',
    },

    // Dates
    reportingMonth: {
      sql: '"REPORTING_MONTH"',
      type: 'time',
      description: 'The month this retention data is reported for',
    },

    // Strings
    organizationRevenueStatus: {
      sql: '"ORGANIZATION_REVENUE_STATUS"',
      type: 'string',
      description: 'Revenue status of the organization for the reporting month',
    },

    saasRevenueActivityType: {
      sql: '"SAAS_REVENUE_ACTIVITY_TYPE"',
      type: 'string',
      description: 'Type of SaaS revenue activity (e.g., at_risk, growing, churned)',
    },

    // Booleans
    isChurningEndOfMonth: {
      sql: '"IS_CHURNING_END_OF_MONTH"',
      type: 'boolean',
      description: 'Whether the organization is churning at the end of the month',
    },

    isChurnedEndOfMonth: {
      sql: '"IS_CHURNED_END_OF_MONTH"',
      type: 'boolean',
      description: 'Whether the organization has churned by the end of the month',
    },

    isActiveStartOfMonth: {
      sql: '"IS_ACTIVE_START_OF_MONTH"',
      type: 'boolean',
      description: 'Whether the organization was active at the start of the month',
    },

    isActiveEndOfMonth: {
      sql: '"IS_ACTIVE_END_OF_MONTH"',
      type: 'boolean',
      description: 'Whether the organization was active at the end of the month',
    },

    isChurnedEndOfMonthAfterActive12m: {
      sql: '"IS_CHURNED_END_OF_MONTH_AFTER_ACTIVE_12M"',
      type: 'boolean',
      description: 'Whether the organization churned after being active for 12+ months',
    },

    wasActive12m: {
      sql: '"WAS_ACTIVE_12M"',
      type: 'boolean',
      description: 'Whether the organization was active for 12+ months',
    },

    isChurnedInNext12m: {
      sql: '"IS_CHURNED_IN_NEXT_12M"',
      type: 'boolean',
      description: 'Whether the organization churned within the next 12 months',
    },

    isWonBackInNext12m: {
      sql: '"IS_WON_BACK_IN_NEXT_12M"',
      type: 'boolean',
      description: 'Whether the organization was won back within the next 12 months',
    },

    isUnder500Usd: {
      sql: '"IS_UNDER_500_USD"',
      type: 'boolean',
      description: 'Whether the organization s revenue is under $500 USD',
    },

    isChurningEndOfMonthOrgAbove500Usd: {
      sql: '"IS_CHURNING_END_OF_MONTH_ORG_ABOVE_500_USD"',
      type: 'boolean',
      description: 'Whether organizations above $500 USD are churning at month end',
    },

    isActiveStartOfMonthOrgAbove500Usd: {
      sql: '"IS_ACTIVE_START_OF_MONTH_ORG_ABOVE_500_USD"',
      type: 'boolean',
      description: 'Whether organizations above $500 USD were active at month start',
    },

    isChurnedEndOfMonthAfterActive12mOrgAbove500Usd: {
      sql: '"IS_CHURNED_END_OF_MONTH_AFTER_ACTIVE_12M_ORG_ABOVE_500_USD"',
      type: 'boolean',
      description: 'Whether organizations above $500 USD churned after 12+ months active',
    },

    wasActive12mOrgAbove500Usd: {
      sql: '"WAS_ACTIVE_12M_ORG_ABOVE_500_USD"',
      type: 'boolean',
      description: 'Whether organizations above $500 USD were active for 12+ months',
    },

    isChurnedInNext12mOrgAbove500Usd: {
      sql: '"IS_CHURNED_IN_NEXT_12M_ORG_ABOVE_500_USD"',
      type: 'boolean',
      description: 'Whether organizations above $500 USD churned in next 12 months',
    },

    isWonBackInNext12mOrgAbove500Usd: {
      sql: '"IS_WON_BACK_IN_NEXT_12M_ORG_ABOVE_500_USD"',
      type: 'boolean',
      description: 'Whether organizations above $500 USD were won back in next 12 months',
    },
  },

  measures: {
    // Aggregations of the final columns
    count: {
      type: 'count',
      sql: '"UNIQUE_KEY"',
    },

    // Revenue and MRR-related measures will use a 'sum' aggregation
    saasRevenueUsd0m: {
      sql: '"SAAS_REVENUE_USD_0M"',
      type: 'sum'
    },

    saasRevenueUsd12m: {
      sql: '"SAAS_REVENUE_USD_12M"',
      type: 'sum'
    },

    leastSaasRevenueUsd0m12m: {
      sql: '"LEAST_SAAS_REVENUE_USD_0M_12M"',
      type: 'sum'
    },
    revenueUsd0m: {
      sql: '"REVENUE_USD_0M"',
      type: 'sum'
    },

    revenueUsd12m: {
      sql: '"REVENUE_USD_12M"',
      type: 'sum'
    },

    leastRevenueUsd0m12m: {
      sql: '"LEAST_REVENUE_USD_0M_12M"',
      type: 'sum'
    },

    saasRevenueCoreProductsUsd12m: {
      sql: '"SAAS_REVENUE_CORE_PRODUCTS_USD_12M"',
      type: 'sum'
    },

    saasRevenueCoreProductsUsd0m: {
      sql: '"SAAS_REVENUE_CORE_PRODUCTS_USD_0M"',
      type: 'sum'
    },

    numSaasCorePrimaryProducts12m: {
      sql: '"NUM_SAAS_CORE_PRIMARY_PRODUCTS_12M"',
      type: 'sum'
    },

    numSaasCorePrimaryProducts0m: {
      sql: '"NUM_SAAS_CORE_PRIMARY_PRODUCTS_0M"',
      type: 'sum'
    },

    saasRevenueUsd: {
      sql: '"SAAS_REVENUE_USD"',
      type: 'sum'
    },

    revenueUsd: {
      sql: '"REVENUE_USD"',
      type: 'sum'
    },

    mrrExpandedYoy: {
      sql: '"MRR_EXPANDED_YOY"',
      type: 'sum'
    },

    mrrCrossSellYoy: {
      sql: '"MRR_CROSS_SELL_YOY"',
      type: 'sum'
    },

    mrrChurnedYoy: {
      sql: '"MRR_CHURNED_YOY"',
      type: 'sum'
    },

    mrrContractedYoy: {
      sql: '"MRR_CONTRACTED_YOY"',
      type: 'sum'
    },

    mrrMom: {
      sql: '"MRR_MOM"',
      type: 'sum'
    },

    mrrNewMom: {
      sql: '"MRR_NEW_MOM"',
      type: 'sum'
    },

    mrrExpandedMom: {
      sql: '"MRR_EXPANDED_MOM"',
      type: 'sum'
    },

    mrrContractedMom: {
      sql: '"MRR_CONTRACTED_MOM"',
      type: 'sum'
    },

    mrrAtRiskMom: {
      sql: '"MRR_AT_RISK_MOM"',
      type: 'sum'
    },

    mrrReturnedMom: {
      sql: '"MRR_RETURNED_MOM"',
      type: 'sum'
    },

    mrrWonBackMom: {
      sql: '"MRR_WON_BACK_MOM"',
      type: 'sum'
    },

    mrrChurnedMom: {
      sql: '"MRR_CHURNED_MOM"',
      type: 'sum'
    },

    orgsNewBusinessMom: {
      sql: '"ORGS_NEW_BUSINESS_MOM"',
      type: 'sum'
    },

    orgsFlatMom: {
      sql: '"ORGS_FLAT_MOM"',
      type: 'sum'
    },

    orgsPriceUpMom: {
      sql: '"ORGS_PRICE_UP_MOM"',
      type: 'sum'
    },

    orgsPriceDownMom: {
      sql: '"ORGS_PRICE_DOWN_MOM"',
      type: 'sum'
    },

    orgsAtRiskMom: {
      sql: '"ORGS_AT_RISK_MOM"',
      type: 'sum'
    },

    orgsReturnMom: {
      sql: '"ORGS_RETURN_MOM"',
      type: 'sum'
    },

    orgsChurnMom: {
      sql: '"ORGS_CHURN_MOM"',
      type: 'sum'
    },

    orgsWinBackMom: {
      sql: '"ORGS_WIN_BACK_MOM"',
      type: 'sum'
    },

    orgsChurningEndOfMonth: {
      sql: '"ORGS_CHURNING_END_OF_MONTH"',
      type: 'sum'
    },

    orgsActiveStartOfMonth: {
      sql: '"ORGS_ACTIVE_START_OF_MONTH"',
      type: 'sum'
    },

    orgsChurnedEndOfMonthAfterActive12m: {
      sql: '"ORGS_CHURNED_END_OF_MONTH_AFTER_ACTIVE_12M"',
      type: 'sum'
    },

    orgsActive12m: {
      sql: '"ORGS_ACTIVE_12M"',
      type: 'sum'
    },

    orgsChurnedInNext12m: {
      sql: '"ORGS_CHURNED_IN_NEXT_12M"',
      type: 'sum'
    },

    orgsWonBackInNext12m: {
      sql: '"ORGS_WON_BACK_IN_NEXT_12M"',
      type: 'sum'
    },

    orgsChurningEndOfMonthOrgsAbove500Usd: {
      sql: '"ORGS_CHURNING_END_OF_MONTH_ORGS_ABOVE_500_USD"',
      type: 'sum'
    },

    orgsActiveStartOfMonthOrgsAbove500Usd: {
      sql: '"ORGS_ACTIVE_START_OF_MONTH_ORGS_ABOVE_500_USD"',
      type: 'sum'
    },

    orgsChurnedEndOfMonthAfterActive12mOrgsAbove500Usd: {
      sql: '"ORGS_CHURNED_END_OF_MONTH_AFTER_ACTIVE_12M_ORGS_ABOVE_500_USD"',
      type: 'sum'
    },

    orgsActive12mOrgsAbove500Usd: {
      sql: '"ORGS_ACTIVE_12M_ORGS_ABOVE_500_USD"',
      type: 'sum'
    },

    orgsChurnedInNext12mOrgsAbove500Usd: {
      sql: '"ORGS_CHURNED_IN_NEXT_12M_ORGS_ABOVE_500_USD"',
      type: 'sum'
    },

    orgsWonBackInNext12mOrgsAbove500Usd: {
      sql: '"ORGS_WON_BACK_IN_NEXT_12M_ORGS_ABOVE_500_USD"',
      type: 'sum'
    },
  },
});