cube('SalesforceOpportunityLineItems', {
  sql_table: 'DBT_SALES_SCORECARD.SCORECARD_SALESFORCE_OPPORTUNITY_LINE_ITEMS',

  joins: {
    SalesforceOpportunities: {
      sql: `${SalesforceOpportunityLineItems.opportunityId} = ${SalesforceOpportunities.opportunityId}`,
      relationship: 'many_to_one',
    },
  },

  dimensions: {
    opportunityId: {
      sql: `${SalesforceOpportunityLineItems}."OPPORTUNITY_ID"`,
      type: 'string',
      title: 'Opportunity ID',
      description: 'Identifier for an opportunity in Salesforce',
      meta: {
        format: 'id',
      },
    },

    lineItemId: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_ID"`,
      type: 'string',
      primaryKey: true,
      description: 'Identifier for a line item (i.e. a product) under an opportunity in Salesforce',
      meta: {
        format: 'id',
      },
    },

    accountId: {
      sql: `${SalesforceOpportunityLineItems}."ACCOUNT_ID"`,
      type: 'string',
      title: 'Account ID',
      description: 'The Salesforce account associated with the opportunity',
      meta: {
        format: 'id',
      },
    },

    opportunityOwnerRegion: {
      sql: `${SalesforceOpportunityLineItems}."OPPORTUNITY_OWNER_REGION"`,
      type: 'string',
      title: 'Opportunity Owner Region',
      description: 'Geographic region of the opportunity owner',
    },

    opportunityOwnerSubRegion: {
      sql: `${SalesforceOpportunityLineItems}."OPPORTUNITY_OWNER_SUB_REGION"`,
      type: 'string',
      title: 'Opportunity Owner Sub-Region',
      description: 'Sub-region of the opportunity owner',
    },

    opportunityOwnerSegment: {
      sql: `${SalesforceOpportunityLineItems}."OPPORTUNITY_OWNER_SEGMENT"`,
      type: 'string',
      title: 'Opportunity Owner Segment',
      description: 'Business segment of the opportunity owner',
    },

    opportunityOwnerSubSegment: {
      sql: `${SalesforceOpportunityLineItems}."OPPORTUNITY_OWNER_SUB_SEGMENT"`,
      type: 'string',
      title: 'Opportunity Owner Sub-Segment',
      description: 'Sub-segment of the opportunity owner',
    },

    qualifyingSourceCategory: {
      sql: `${SalesforceOpportunityLineItems}."QUALIFYING_SOURCE_CATEGORY"`,
      type: 'string',
      title: 'Qualifying Source Category',
      description: 'Category of the qualifying source',
    },

    qualifyingHorseman: {
      sql: `${SalesforceOpportunityLineItems}."QUALIFYING_HORSEMAN"`,
      type: 'string',
      title: 'Qualifying Horseman',
      description: 'The qualifying horseman (AE, SDR, etc.)',
    },

    productCode: {
      sql: `${SalesforceOpportunityLineItems}."PRODUCT_CODE"`,
      type: 'string',
      title: 'Product Code',
      description: 'The type of product the line item is for, eg "EOR", "IC"'
    },

    lineItemName: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_NAME"`,
      type: 'string',
      title: 'Line Item Name',
      description: 'The name of the line item',
    },

    productName: {
      sql: `${SalesforceOpportunityLineItems}."PRODUCT_NAME"`,
      type: 'string',
      title: 'Product Name',
      description: 'Name of the product',
    },

    lineItemCountryName: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_COUNTRY_NAME"`,
      type: 'string',
      title: 'Line Item Country Name',
      description: 'The country that the line item applies to',
    },

    orderFormYear: {
      sql: `${SalesforceOpportunityLineItems}."ORDER_FORM_YEAR"`,
      type: 'string',
      title: 'Order Form Year',
      description: 'In Dealhub, different years of a deal are recorded as separate line items. This tells us the year that the line item is for (e.g. "Year 1")',
    },

    businessUnit: {
      sql: `${SalesforceOpportunityLineItems}."BUSINESS_UNIT"`,
      type: 'string',
      title: 'Business Unit',
      description: 'The business unit that the primary product in question belongs to',
    },

    primaryProductCode: {
      sql: `${SalesforceOpportunityLineItems}."PRIMARY_PRODUCT_CODE"`,
      type: 'string',
      title: 'Primary Product Code',
      description: 'The product code of the primary product, as written in Salesforce\'s Product 2 object (e.g. EOR)',
    },

    lifecycleOpportunityLineItemType: {
      sql: `${SalesforceOpportunityLineItems}."LIFECYCLE_OPPORTUNITY_LINE_ITEM_TYPE"`,
      type: 'string',
      title: 'Lifecycle Opportunity Line Item Type',
      description: 'Product level information about what part of the customer\'s lifecycle the line item represents.',
    },

    opportunityLineItemTypeGtm: {
      sql: `${SalesforceOpportunityLineItems}."OPPORTUNITY_TYPE_GTM"`,
      type: 'string',
      title: 'Opportunity Type GTM',
      description: 'Type of opportunity according to the 2025 sales plan.',
    },

    lineItemQuantity: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_QUANTITY"`,
      type: 'number',
      title: 'Line Item Quantity',
      description: 'The number of forecasted items needed for this opportunity.',
    },

    lineItemQuantityFirstPayCycle: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_QUANTITY_FIRST_PAY_CYCLE"`,
      type: 'number',
      title: 'Line Item Quantity First Pay Cycle',
      description: 'Quantity for the first pay cycle',
    },

    lineItemUnitPrice: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_UNIT_PRICE"`,
      type: 'number',
      title: 'Line Item Unit Price',
      description: 'The price per unit paid by the customer in question, after discounts',
    },

    lineItemListPrice: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_LIST_PRICE"`,
      type: 'number',
      title: 'Line Item List Price',
      description: 'The list price per unit before discounts',
    },

    lineItemExpectedMrr: {
      sql: `${SalesforceOpportunityLineItems}."EXPECTED_MRR"`,
      type: 'number',
      title: 'Expected MRR',
      description: 'The last date for which the deal is active',
    },

    netPrice: {
      sql: `${SalesforceOpportunityLineItems}."NET_PRICE"`,
      type: 'number',
      title: 'Net Price',
      description: 'The price for one unit, for one month',
    },

    discount: {
      sql: `${SalesforceOpportunityLineItems}."DISCOUNT"`,
      type: 'number',
      title: 'Discount',
      description: 'Discount percentage applied to the line item',
    },

    orderFormMinimumPayment: {
      sql: `${SalesforceOpportunityLineItems}."ORDER_FORM_MINIMUM_PAYMENT"`,
      type: 'number',
      title: 'Order Form Minimum Payment',
      description: 'Minimum payment for the line item',
    },

    orderFormDuration: {
      sql: `${SalesforceOpportunityLineItems}."ORDER_FORM_DURATION"`,
      type: 'number',
      title: 'Order Form Duration',
      description: 'The duration of the deal, in months',
    },

    countParallelRuns: {
      sql: `${SalesforceOpportunityLineItems}."COUNT_PARALLEL_RUNS"`,
      type: 'number',
      title: 'Count Parallel Runs',
      description: 'Count of parallel runs associated with the opportunity line item.',
    },

    dcrFeePercent: {
      sql: `${SalesforceOpportunityLineItems}."DCR_FEE_PERCENT"`,
      type: 'number',
      title: 'DCR Fee Percent',
      description: 'Percent DCR fee for the quote line item',
    },

    dcrFeeType: {
      sql: `${SalesforceOpportunityLineItems}."DCR_FEE_TYPE"`,
      type: 'string',
      title: 'DCR Fee Type',
      description: 'Type of DCR fee for the quote line item',
    },

    icContractType: {
      sql: `${SalesforceOpportunityLineItems}."IC_CONTRACT_TYPE"`,
      type: 'string',
      title: 'IC Contract Type',
      description: 'Type of IC Contract for the quote line item',
    },

    isFirstStartYear: {
      sql: `${SalesforceOpportunityLineItems}."IS_FIRST_START_YEAR"`,
      type: 'boolean',
      title: 'Is First Start Year',
      description: 'True if the year of the order form start date is the first for the opportunity the line item is for',
    },

    isFirstInvoiceYear: {
      sql: `${SalesforceOpportunityLineItems}."IS_FIRST_INVOICE_YEAR"`,
      type: 'boolean',
      title: 'Is First Invoice Year',
      description: 'True if the year of the first_invoice_date is the first for the opportunity the line item is for',
    },

    firstInvoiceDate: {
      sql: `${SalesforceOpportunityLineItems}."FIRST_INVOICE_DATE"`,
      type: 'time',
      title: 'First Invoice Date',
      description: 'The date of the first invoice for each line item',
    },

    orderFormStartDate: {
      sql: `${SalesforceOpportunityLineItems}."ORDER_FORM_START_DATE"`,
      type: 'time',
      title: 'Order Form Start Date',
      description: 'The first date for which the deal is active',
    },

    orderFormEndDate: {
      sql: `${SalesforceOpportunityLineItems}."ORDER_FORM_END_DATE"`,
      type: 'time',
      title: 'Order Form End Date',
      description: 'End date of the order form',
    },

    salesQualifiedDate: {
      sql: `${SalesforceOpportunityLineItems}."SALES_QUALIFIED_DATE"`,
      type: 'time',
      title: 'Sales Qualified Date',
      description: 'Date when the opportunity was sales qualified',
    },

    lineItemCreatedAt: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_CREATED_AT"`,
      type: 'time',
      title: 'Line Item Created At',
      description: 'The time when the line item was created',
    },

    lineItemLastModifiedAt: {
      sql: `${SalesforceOpportunityLineItems}."LINE_ITEM_LAST_MODIFIED_AT"`,
      type: 'time',
      title: 'Line Item Last Modified At',
      description: 'The last time the line item was modified',
    },
  },

  measures: {
    count: {
      sql: 'line_item_id',
      type: 'count',
      title: 'Count',
    },

    crossSellArr: {
      sql: `${lineItemExpectedMrr} * 12`,
      type: 'sum',
      title: 'Cross Sell ARR',
      meta: {
        groupLabel: 'Metric_OL',
        format: 'currency',
      },
      description: '$ Cross Sell ARR',
      filters: [{
        sql: `${opportunityLineItemTypeGtm} = 'cross_sell'`,
      }],
    },
  },
});