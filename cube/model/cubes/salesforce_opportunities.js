cube('SalesforceOpportunities', {
  sql_table: 'DBT_SALES_SCORECARD.SCORECARD_SALESFORCE_OPPORTUNITIES',
  title: `Salesforce Opportunities`,
/*
  joins: {
    SalesforceUsers: {
      sql: `${SalesforceOpportunities.opportunityOwnerId} = ${SalesforceUsers.userId}`,
      relationship: 'many_to_one',
    },
    SalesforceUsersDaily: {
      sql: `${SalesforceOpportunities.opportunityOwnerId} = ${SalesforceUsersDaily.userId}`,
      relationship: 'many_to_one',
    },
  },
*/
  dimensions: {
    opportunityOwnerIdOpportunityCreation: {
      sql: '"OPPORTUNITY_OWNER_ID_OPPORTUNITY_CREATION"',
      type: 'string',
      description: 'User ID of the owner of the opportunity at the time it was created',
    },

    opportunityMainContactIdOpportunityCreation: {
      sql: '"OPPORTUNITY_MAIN_CONTACT_ID_OPPORTUNITY_CREATION"',
      type: 'string',
      description: 'User ID of the main contact at the time of opportunity creation',
    },

    opportunitySdrOwnerIdOpportunityCreation: {
      sql: '"OPPORTUNITY_SDR_OWNER_ID_OPPORTUNITY_CREATION"',
      type: 'string',
      description: 'User ID of the SDR Owner at the time of opportunity creation',
    },

    opportunityId: {
      sql: '"OPPORTUNITY_ID"',
      type: 'string',
      primaryKey: true,
      description: 'Identifier for an opportunity in Salesforce',
      meta: {
        format: 'id',
      },
    },

    opportunityOwnerId: {
      sql: '"OPPORTUNITY_OWNER_ID"',
      type: 'string',
      description: 'The owner of the opportunity',
      meta: {
        format: 'id',
      },
    },

    opportunitySdrOwnerId: {
      sql: '"OPPORTUNITY_SDR_OWNER_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    opportunityMainContactId: {
      sql: '"OPPORTUNITY_MAIN_CONTACT_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    opportunityMainPocContactId: {
      sql: '"OPPORTUNITY_MAIN_POC_CONTACT_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    accountId: {
      sql: '"ACCOUNT_ID"',
      type: 'string',
      description: 'The Salesforce account associated with the opportunity',
      meta: {
        format: 'id',
      },
    },

    quoteNumber: {
      sql: '"QUOTE_NUMBER"',
      type: 'string',
    },

    quoteId: {
      sql: '"QUOTE_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    quoteOwnerId: {
      sql: '"QUOTE_OWNER_ID"',
      type: 'string',
      description: 'User ID of the quote\'s owner',
      meta: {
        format: 'id',
      },
    },

    globalPayrollAccountOwnerId: {
      sql: '"GLOBAL_PAYROLL_ACCOUNT_OWNER_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    opportunityHrSolutionsConsultantId: {
      sql: '"OPPORTUNITY_HR_SOLUTIONS_CONSULTANT_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    globalPayrollSolutionEngineerUserId: {
      sql: '"GLOBAL_PAYROLL_SOLUTION_ENGINEER_USER_ID"',
      type: 'string',
      description: 'User ID of the GP Solution Engineer for the opportunity; global_payroll_solution_engineer_user_c in Salesforce',
      meta: {
        format: 'id',
      },
    },

    peoSolutionsConsultantId: {
      sql: '"PEO_SOLUTIONS_CONSULTANT_ID"',
      type: 'string',
      description: 'User ID of the PEO Solution Consultant for the opportunity; peo_solutions_consultant_c in Salesforce',
      meta: {
        format: 'id',
      },
    },

    opportunityName: {
      sql: '"OPPORTUNITY_NAME"',
      type: 'string',
      description: 'Name of the opportunity',
    },

    opportunityType: {
      sql: '"OPPORTUNITY_TYPE"',
      type: 'string',
    },

    stageName: {
      sql: '"STAGE_NAME"',
      type: 'string',
      description: 'Status of opportunity on salesforce.',
    },

    stageNameOrdered: {
      sql: '"STAGE_NAME_ORDERED"',
      type: 'string',
    },

    opportunityOwnerRegion: {
      sql: '"OPPORTUNITY_OWNER_REGION"',
      type: 'string',
    },

    opportunityOwnerSubRegion: {
      sql: '"OPPORTUNITY_OWNER_SUB_REGION"',
      type: 'string',
    },

    opportunityOwnerSegment: {
      sql: '"OPPORTUNITY_OWNER_SEGMENT"',
      type: 'string',
    },

    lostReason: {
      sql: '"LOST_REASON"',
      type: 'string',
      description: 'The reason the opportunity was lost',
    },

    lostSubReason: {
      sql: '"LOST_SUB_REASON"',
      type: 'string',
      description: 'More detailed reason of why the opportunity was lost',
    },

    lossDetail: {
      sql: '"LOSS_DETAIL"',
      type: 'string',
    },

    competitorDetail: {
      sql: '"COMPETITOR_DETAIL"',
      type: 'string',
    },

    competitor: {
      sql: '"COMPETITOR"',
      type: 'string',
    },

    partnerLeadSource: {
      sql: '"PARTNER_LEAD_SOURCE"',
      type: 'string',
    },

    opportunityLeadSource: {
      sql: '"OPPORTUNITY_LEAD_SOURCE"',
      type: 'string',
      description: 'Lead source of main poc of opportunity. Used for identifying inbound vs outbound leads, with some detail',
    },

    opportunityLeadSourceCategory: {
      sql: '"OPPORTUNITY_LEAD_SOURCE_CATEGORY"',
      type: 'string',
    },

    forecastingCategory: {
      sql: '"FORECASTING_CATEGORY"',
      type: 'string',
    },

    productCodeList: {
      sql: '"PRODUCT_CODE_LIST"',
      type: 'string',
    },

    lifecycleOpportunityType: {
      sql: '"LIFECYCLE_OPPORTUNITY_TYPE"',
      type: 'string',
    },

    opportunityTypeGtm: {
      sql: '"OPPORTUNITY_TYPE_GTM"',
      type: 'string',
    },

    onboardingJourneyTypes: {
      sql: '"ONBOARDING_JOURNEY_TYPES"',
      type: 'string',
    },

    mainValue: {
      sql: '"MAIN_VALUE"',
      type: 'string',
      description: 'Main value provided by Deel to the customer specified in Salesforce',
    },

    mainChallenge: {
      sql: '"MAIN_CHALLENGE"',
      type: 'string',
      description: 'Main challenge faced by customer specified in Salesforce',
    },

    qualifyingSourceType: {
      sql: '"QUALIFYING_SOURCE_TYPE"',
      type: 'string',
    },

    qualifyingSourceCategory: {
      sql: '"QUALIFYING_SOURCE_CATEGORY"',
      type: 'string',
    },

    qualifyingHorseman: {
      sql: '"QUALIFYING_HORSEMAN"',
      type: 'string',
    },

    dealRoomStatus: {
      sql: '"DEAL_ROOM_STATUS"',
      type: 'string',
    },

    lossStage: {
      sql: '"LOSS_STAGE"',
      type: 'string',
    },

    missingProductFeatures: {
      sql: '"MISSING_PRODUCT_FEATURES"',
      type: 'string',
    },

    missingProductFeaturesDetail: {
      sql: '"MISSING_PRODUCT_FEATURES_DETAIL"',
      type: 'string',
    },

    aiNotesClosedLostReasonCategory: {
      sql: '"AI_NOTES_CLOSED_LOST_REASON_CATEGORY"',
      type: 'string',
    },

    aiNotesClosedLostSummary: {
      sql: '"AI_NOTES_CLOSED_LOST_SUMMARY"',
      type: 'string',
    },

    aiNotesCompetitor: {
      sql: '"AI_NOTES_COMPETITOR"',
      type: 'string',
    },

    aiNotesPricingSpecifics: {
      sql: '"AI_NOTES_PRICING_SPECIFICS"',
      type: 'string',
    },

    aiNotesProspectsPainPoints: {
      sql: '"AI_NOTES_PROSPECTS_PAIN_POINTS"',
      type: 'string',
    },

    aiNotesExistingSystems: {
      sql: '"AI_NOTES_EXISTING_SYSTEMS"',
      type: 'string',
    },

    quoteStatus: {
      sql: '"QUOTE_STATUS"',
      type: 'string',
    },

    quoteAgreementTerm: {
      sql: '"QUOTE_AGREEMENT_TERM"',
      type: 'string',
    },

    discountJustification: {
      sql: '"DISCOUNT_JUSTIFICATION"',
      type: 'string',
    },

    discountRationale: {
      sql: '"DISCOUNT_RATIONALE"',
      type: 'string',
    },

    dealType: {
      sql: '"DEAL_TYPE"',
      type: 'string',
    },

    quotePaymentFrequency: {
      sql: '"QUOTE_PAYMENT_FREQUENCY"',
      type: 'string',
    },

    quotePaymentTerm: {
      sql: '"QUOTE_PAYMENT_TERM"',
      type: 'string',
    },

    payspaceSaleType: {
      sql: '"PAYSPACE_SALE_TYPE"',
      type: 'string',
    },

    discoverySheet: {
      sql: '"DISCOVERY_SHEET"',
      type: 'string',
      description: 'Link to the Pre-Sale: Global Payroll Discovery Sheet',
    },

    metrics: {
      sql: '"METRICS"',
      type: 'string',
      description: 'MEDDICC - Quantifiable indicators that assess the value proposition of a solution. Metrics can be financial, time efficiency-related, or people-oriented',
    },

    economicBuyer: {
      sql: '"ECONOMIC_BUYER"',
      type: 'string',
      description: 'MEDDICC - Salesforce Contact ID for the individual with decision-making authority and budget control.',
    },

    decisionProcess: {
      sql: '"DECISION_PROCESS"',
      type: 'string',
      description: 'MEDDICC - Understanding how an organization makes and executes decisions.',
    },

    decisionCriteria: {
      sql: '"DECISION_CRITERIA"',
      type: 'string',
      description: 'MEDDICC - Involves evaluating vendors based on technical and business criteria.',
    },

    identifyPain: {
      sql: '"IDENTIFY_PAIN"',
      type: 'string',
      description: 'MEDDICC - Three-step process involving identifying, indicating (quantifying), and implicating the pain.',
    },

    competitorListClosedWon: {
      sql: '"COMPETITOR_LIST_CLOSED_WON"',
      type: 'string',
      description: 'Name of the competitor we won the opportunity',
    },

    champion: {
      sql: '"CHAMPION"',
      type: 'string',
      description: 'MEDDICC - Salesforce Contact ID identifying a stakeholder within the client’s organization who owns the pain and has influence.',
    },

    championDetails: {
      sql: '"CHAMPION_DETAILS"',
      type: 'string',
      description: 'MEDDICC - Details about the opportunity champion',
    },

    nextStep: {
      sql: '"NEXT_STEP"',
      type: 'string',
      description: 'Details about the next step required in the opportunity',
    },

    finalQuoteApprovalStatus: {
      sql: '"FINAL_QUOTE_APPROVAL_STATUS"',
      type: 'string',
      description: 'Status of the approval, typically one of APPROVED, WAITING, REJECTED',
    },

    firstQuoteApprover: {
      sql: '"FIRST_QUOTE_APPROVER"',
      type: 'string',
      description: 'The first user who approved the quote connected to the opportunity',
    },

    lastQuoteApprover: {
      sql: '"LAST_QUOTE_APPROVER"',
      type: 'string',
      description: 'The last user who approved the quote connected to the opportunity',
    },

    firstQuoteApprovalReason: {
      sql: '"FIRST_QUOTE_APPROVAL_REASON"',
      type: 'string',
    },

    lastQuoteApprovalReason: {
      sql: '"LAST_QUOTE_APPROVAL_REASON"',
      type: 'string',
    },

    autoApprover: {
      sql: '"AUTO_APPROVER"',
      type: 'string',
      description: 'Name of the senior manager/director/exec by whom a quote was automatically approved',
    },

    billingTerm: {
      sql: '"BILLING_TERM"',
      type: 'string',
    },

    closedWonReason: {
      sql: '"CLOSED_WON_REASON"',
      type: 'string',
      description: 'The reason why the opportunity could won',
    },

    closedWonDetails: {
      sql: '"CLOSED_WON_DETAILS"',
      type: 'string',
      description: 'The other reason why we could won the opportunity',
    },

    originalOrderFormOpportunityIds: {
      sql: '"ORIGINAL_ORDER_FORM_OPPORTUNITY_IDS"',
      type: 'string',
    },

    methodOfBooking: {
      sql: '"METHOD_OF_BOOKING"',
      type: 'string',
    },

    numProducts: {
      sql: '"NUM_PRODUCTS"',
      type: 'number',
      description: 'Number of primary products in total on all the opportunity\'s line items, excluding DHR',
    },

    eorQuantity: {
      sql: '"EOR_QUANTITY"',
      type: 'number',
    },

    icQuantity: {
      sql: '"IC_QUANTITY"',
      type: 'number',
    },

    itQuantity: {
      sql: '"IT_QUANTITY"',
      type: 'number',
    },

    gpQuantity: {
      sql: '"GP_QUANTITY"',
      type: 'number',
    },

    shdQuantity: {
      sql: '"SHD_QUANTITY"',
      type: 'number',
    },

    dhrQuantity: {
      sql: '"DHR_QUANTITY"',
      type: 'number',
    },

    engQuantity: {
      sql: '"ENG_QUANTITY"',
      type: 'number',
    },

    mobQuantity: {
      sql: '"MOB_QUANTITY"',
      type: 'number',
    },

    peoQuantity: {
      sql: '"PEO_QUANTITY"',
      type: 'number',
    },

    uspQuantity: {
      sql: '"USP_QUANTITY"',
      type: 'number',
    },

    expectedMrr: {
      sql: '"EXPECTED_MRR"',
      type: 'number',
    },

    pipelineArrGenerated: {
      sql: '"PIPELINE_ARR_GENERATED"',
      type: 'number',
      description: 'The sum of sales\' ARR forecasts for all opportunities, regardless of stage (pre-qualification excluded)',
    },

    pipelineArrOpen: {
      sql: '"PIPELINE_ARR_OPEN"',
      type: 'number',
      description: 'The sum of sales\' ARR forecasts for opportunities that are not Closed',
    },

    closedWonArrForecast: {
      sql: '"CLOSED_WON_ARR_FORECAST"',
      type: 'number',
    },

    closedLostArrForecast: {
      sql: '"CLOSED_LOST_ARR_FORECAST"',
      type: 'number',
    },

    realizedRevenue: {
      sql: '"REALIZED_REVENUE"',
      type: 'number',
      description: 'Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the opportunity',
    },

    estimatedSqoArrForecast: {
      sql: '"ESTIMATED_SQO_ARR_FORECAST"',
      type: 'number',
      description: 'An estimate of Closed Won ARR based on historical SQO > Closed Won conversion rate (we use dates between 12 months ago and 4 months ago) multiplied by total pipeline generated',
    },

    sqoClosedWonRatioLastMonth: {
      sql: '"SQO_CLOSED_WON_RATIO_LAST_MONTH"',
      type: 'number',
    },

    numDaysSinceLastStageChange: {
      sql: '"NUM_DAYS_SINCE_LAST_STAGE_CHANGE"',
      type: 'number',
    },

    winProbability: {
      sql: '"WIN_PROBABILITY"',
      type: 'number',
    },

    quoteDiscount: {
      sql: '"QUOTE_DISCOUNT"',
      type: 'number',
      description: 'Total discount for a quote, expressed as a decimal percentage.',
    },

    tcvUsd: {
      sql: '"TCV_USD"',
      type: 'number',
      description: 'Total Contract Value for the quote - grand_total on the Quote object in Salesforce',
    },

    loyaltyCredits: {
      sql: '"LOYALTY_CREDITS"',
      type: 'number',
      description: 'Discounted amount in USD for loyalty credits, tracked on the Opportunity object in Salesforce',
    },

    partnerCredits: {
      sql: '"PARTNER_CREDITS"',
      type: 'number',
      description: 'Discounted amount in USD for partner credits, tracked on the Opportunity object in Salesforce',
    },

    creditRolloverPercentAllowed: {
      sql: '"CREDIT_ROLLOVER_PERCENT_ALLOWED"',
      type: 'number',
      description: 'Specifies the percentage of the yearly order form cost than can be rolled over into the next year.',
    },

    isWon: {
      sql: '"IS_WON"',
      type: 'boolean',
    },

    isNoShow: {
      sql: '"IS_NO_SHOW"',
      type: 'boolean',
    },

    orderForm: {
      sql: '"ORDER_FORM"',
      type: 'string',
    },

    isCreatedFromProspect: {
      sql: '"IS_CREATED_FROM_PROSPECT"',
      type: 'boolean',
    },

    isSupersedingQuote: {
      sql: '"IS_SUPERSEDING_QUOTE"',
      type: 'boolean',
      description: 'Flags if the order form is superseding the original one for the Account',
    },

    isFromLegalPadMigration: {
      sql: '"IS_FROM_LEGAL_PAD_MIGRATION"',
      type: 'boolean',
    },

    isCreditRolloverEnabled: {
      sql: '"IS_CREDIT_ROLLOVER_ENABLED"',
      type: 'boolean',
      description: 'True if the order form includes the year-over-year credit rollover term, which allows unused credits to be rolled over into next year.',
    },

    isMultiProduct: {
      sql: '"IS_MULTI_PRODUCT"',
      type: 'boolean',
      description: 'True if the opportunity\'s line items have more than one primary product, excluding DHR',
    },

    hasQuote: {
      sql: '"HAS_QUOTE"',
      type: 'boolean',
      description: 'True if there is a quote connected to the opportunity, via opportunity_id',
    },

    hasApprovedQuote: {
      sql: '"HAS_APPROVED_QUOTE"',
      type: 'boolean',
    },

    hasAutoApprovedQuote: {
      sql: '"HAS_AUTO_APPROVED_QUOTE"',
      type: 'boolean',
      description: 'The quote was approved automatically (DealHub comment contains the string "automatically approved")',
    },

    hasSyncingQuote: {
      sql: '"HAS_SYNCING_QUOTE"',
      type: 'boolean',
      description: 'Matches the value of is_syncing in Salesforce.Quote for the relevant quote',
    },

    firstDemoDate: {
      sql: '"FIRST_DEMO_DATE"',
      type: 'time',
      description: 'The date of the first demo being held for the opportunity',
    },

    salesQualifiedDate: {
      sql: '"SALES_QUALIFIED_DATE"',
      type: 'time',
      description: 'The date of when the opportunity was converted into a Sales Qualified Stage',
    },

    opportunityCloseDate: {
      sql: '"OPPORTUNITY_CLOSE_DATE"',
      type: 'time',
      description: 'The date of when the opportunity was closed (with any outcome)',
    },

    opportunityDecidedDate: {
      sql: '"OPPORTUNITY_DECIDED_DATE"',
      type: 'time',
      description: 'won or lost date',
    },

    opportunityWonDate: {
      sql: '"OPPORTUNITY_WON_DATE"',
      type: 'time',
      description: 'For order forms with deal_room_status = WON, the date that the order form was signed; for Closed Won opps without order forms, opportunity_close_date',
    },

    closedWonDate: {
      sql: '"CLOSED_WON_DATE"',
      type: 'time',
      description: 'The date an opportunity was Closed Won',
    },

    firstInvoiceDate: {
      sql: '"FIRST_INVOICE_DATE"',
      type: 'time',
    },

    orderFormSignedDate: {
      sql: '"ORDER_FORM_SIGNED_DATE"',
      type: 'time',
      description: 'Order Form signature date. Defined when DealRoom Status moves to `won`.',
    },

    mediccLastUpdated: {
      sql: '"MEDICC_LAST_UPDATED"',
      type: 'time',
      description: 'Stamps the date of when any MEDDICC field is updated',
    },

    nextStepDate: {
      sql: '"NEXT_STEP_DATE"',
      type: 'time',
      description: 'Date of the next step',
    },

    preQualificationDate: {
      sql: '"PRE_QUALIFICATION_DATE"',
      type: 'time',
      description: 'The date when the opportunity was converted to Pre-Qualification Stage',
    },

    evaluationDate: {
      sql: '"EVALUATION_DATE"',
      type: 'time',
      description: 'The date when the opportunity was converted to Evaluation Stage',
    },

    proposalNegotiationDate: {
      sql: '"PROPOSAL_NEGOTIATION_DATE"',
      type: 'time',
      description: 'The date when the opportunity was converted to Proposal Negotiation Stage',
    },

    mutualAgreementDate: {
      sql: '"MUTUAL_AGREEMENT_DATE"',
      type: 'time',
      description: 'The date when the opportunity was converted to Mutual Agreement Stage',
    },

    onboardingDate: {
      sql: '"ONBOARDING_DATE"',
      type: 'time',
      description: 'The date when the opportunity was converted to Onboarding Stage',
    },

    daysInSqo: {
      sql: '"DAYS_IN_SQO"',
      type: 'number',
      description: 'Number of days between the Sales Qualified Date and the Next Stage Date.',
    },

    daysInEvaluation: {
      sql: '"DAYS_IN_EVALUATION"',
      type: 'number',
      description: 'Number of days between the Evaluation Date and the Next Stage Date.',
    },

    daysInProposal: {
      sql: '"DAYS_IN_PROPOSAL"',
      type: 'number',
      description: 'Number of days between the Proposal / Negotiation Date and the Next Stage Date.',
    },

    daysInMutualAgreement: {
      sql: '"DAYS_IN_MUTUAL_AGREEMENT"',
      type: 'number',
      description: 'Number of days between the Mutual Agreement Date and the Next Stage Date.',
    },

    daysInOnboarding: {
      sql: '"DAYS_IN_ONBOARDING"',
      type: 'number',
      description: 'Number of days between the Onboarding Date and the Next Stage Date.',
    },

    opportunityCreatedAt: {
      sql: '"OPPORTUNITY_CREATED_AT"',
      type: 'time',
      description: 'The time of when the opportunity was created',
    },

    quoteCreatedAt: {
      sql: '"QUOTE_CREATED_AT"',
      type: 'time',
      description: 'Time when the quote was created',
    },

    quoteLastModifiedAt: {
      sql: '"QUOTE_LAST_MODIFIED_AT"',
      type: 'time',
      description: 'Time when the quote was last modified',
    },

    firstQuoteApprovalAt: {
      sql: '"FIRST_QUOTE_APPROVAL_AT"',
      type: 'time',
      description: 'The first time the quote connected to the opportunity was approved',
    },

    lastQuoteApprovalAt: {
      sql: '"LAST_QUOTE_APPROVAL_AT"',
      type: 'time',
      description: 'The last time the quote connected to the opportunity was approved',
    },

    avgSalesCycle: {
      sql: `CAST(EXTRACT(EPOCH FROM CAST(${opportunityCloseDate} AS TIMESTAMP_LTZ)) - EXTRACT(EPOCH FROM CAST(${salesQualifiedDate} AS TIMESTAMP_LTZ)) AS DECIMAL(19, 9)) / 86400`,
      type: 'number',
      title: 'Sales Cycle',
    },

    countForSalesCycle: {
      sql: `CASE WHEN ${SalesforceUsersDaily.salesRole} = 'AE' AND ${opportunityType} <> 'New Business' THEN FALSE ELSE TRUE END`,
      type: 'boolean',
      title: 'Count for sales cycle',
    },

    opportunityMobilitySolutionsConsultantId: {
      sql: '"OPPORTUNITY_MOBILITY_SOLUTIONS_CONSULTANT_ID"',
      type: 'string',
      meta: {
        format: 'id',
      },
    },

    relatedAssociatedOpportunityId: {
      sql: '"RELATED_ASSOCIATED_OPPORTUNITY_ID"',
      type: 'string',
      description: 'Opportunity ID of the original opportunity depending on the situation.',
      meta: {
        format: 'id',
      },
    },

    renewalOpportunityId: {
      sql: '"RENEWAL_OPPORTUNITY_ID"',
      type: 'string',
      description: 'Opportunity ID of the Renewal Opportunity for this Opp',
      meta: {
        format: 'id',
      },
    },

    opportunityOwnerSubSegment: {
      sql: '"OPPORTUNITY_OWNER_SUB_SEGMENT"',
      type: 'string',
    },

    qualifyingSourceCategoryGtm: {
      sql: '"QUALIFYING_SOURCE_CATEGORY_GTM"',
      type: 'string',
      description: 'Identifies the primary source category qualifying the opportunity, such as Marketing Influenced or Partner Influenced.',
    },

    partnershipSubType: {
      sql: '"PARTNERSHIP_SUB_TYPE"',
      type: 'string',
      description: 'Sub-type of the partnership associated with opportunity.',
    },

    winnAiChampion: {
      sql: '"WINN_AI_CHAMPION"',
      type: 'string',
      description: 'Field enriched by WINN AI with the champion based on a call linked to the opportunity',
    },

    winnAiEconomicBuyer: {
      sql: '"WINN_AI_ECONOMIC_BUYER"',
      type: 'string',
      description: 'Field enriched by WINN AI with the economic buyer based on a call linked to the opportunity',
    },

    lateRenewalDdExceptionDays: {
      sql: '"LATE_RENEWAL_DD_EXCEPTION_DAYS"',
      type: 'number',
      description: 'Number of days that Deal Desk is allowing an opportunity to be renewed after its deadline.',
    },

    autoRenewalOptOutDays: {
      sql: '"AUTO_RENEWAL_OPT_OUT_DAYS"',
      type: 'number',
      description: 'Number of days of notice that the client must give to opt out of auto-renewing this contract.',
    },

    isRenewal: {
      sql: '"IS_RENEWAL"',
      type: 'boolean',
      description: 'Opportunity Type is Sales Led Renewal or Auto-Renewal',
    },

    isSalesLedRenewal: {
      sql: '"IS_SALES_LED_RENEWAL"',
      type: 'boolean',
      description: 'Opportunity Type is Sales Led Renewal',
    },

    hasAutoRenewal: {
      sql: '"HAS_AUTO_RENEWAL"',
      type: 'boolean',
      description: 'True if the order form automatically renews after the end date.',
    },

    hasOptedOutOfAutoRenewal: {
      sql: '"HAS_OPTED_OUT_OF_AUTO_RENEWAL"',
      type: 'boolean',
      description: 'True if the client has opted out of auto renewing this renewal opportunity',
    },

    isWinnAiOpp: {
      sql: '"IS_WINN_AI_OPP"',
      type: 'boolean',
      description: 'Boolean Field to determine if the opp is being enriched by WINN.AI',
    },

    opportunityGoLiveDate: {
      sql: '"OPPORTUNITY_GO_LIVE_DATE"',
      type: 'time',
    },

    orderFormStartDate: {
      sql: '"ORDER_FORM_START_DATE"',
      type: 'time',
    },

    orderFormEndDate: {
      sql: '"ORDER_FORM_END_DATE"',
      type: 'time',
    },

    previousAutoRenewalOptOutDate: {
      sql: '"PREVIOUS_AUTO_RENEWAL_OPT_OUT_DATE"',
      type: 'time',
      description: 'For a renewal opportunity, this is auto renewal opt out date of the original opportunity.',
    },

    optedOutOfAutoRenewalDate: {
      sql: '"OPTED_OUT_OF_AUTO_RENEWAL_DATE"',
      type: 'time',
      description: 'The date that the client gave notice to Deel for not auto-renewing their order form.',
    },

    quoteStartDate: {
      sql: '"QUOTE_START_DATE"',
      type: 'time',
      description: 'The quote agreement\'s start date.',
    },

    quoteEndDate: {
      sql: '"QUOTE_END_DATE"',
      type: 'time',
      description: 'The quote agreement\'s end date.',
    },

    orderFormDurationMonths: {
      sql: '"ORDER_FORM_DURATION_MONTHS"',
      type: 'number',
    },

    isUpfrontBillingTerm: {
      sql: '"IS_UPFRONT_BILLING_TERM"',
      type: 'boolean',
    },

    hasDhr: {
      sql: '"HAS_DHR"',
      type: 'boolean',
      description: 'True if the opportunity has a dhr product on the opportunity_line_item',
    },

    opportunityLostDate: {
      sql: '"OPPORTUNITY_LOST_DATE"',
      type: 'time',
    },

    // todo add parameter for time range selection
  },

  measures: {
    count: {
      sql: 'opportunity_id',
      type: 'count',
      title: 'Count',
      meta: { groupLabel: 'Metric' },
    },

    opportunityIdCountDistinct: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'Count of Distinct Opportunities',
      meta: { groupLabel: 'Metric' },
    },

    avgSalesCycleAverage: {
      sql: `${avgSalesCycle}`,
      type: 'avg',
      title: 'Sales Cycle Average',
      description: 'Days between Sales Qualified Date and Closed Date, for Closed Won opportunities',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `${countForSalesCycle} = true` },
      ],
    },

    wonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'Won Opps',
      description: '# Won Opps: Count of unique opportunity IDs for Closed Won opportunities.',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${isWon} = true` },
      ],
    },

    crossSellWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'Cross Sell Won Opps',
      description: '# Won Opps: Count of unique opportunity IDs for Closed Won opportunities with a "cross_sell" GTM type.',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `${opportunityTypeGtm} = 'cross_sell'` },
      ],
    },

    lostOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'Lost Opps',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${stageName} = 'Closed Lost'` },
      ],
    },

    accountIdCountDistinct: {
      sql: `${accountId}`,
      type: 'count_distinct',
      title: 'Accounts With Won Opps',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${stageName} = 'Closed Won'` },
      ],
    },

    accountIdCountDistinctCopy: {
      sql: `${accountId}`,
      type: 'count_distinct',
      title: 'Accounts With Closed Opps',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${stageName} IN ('Closed Won', 'Closed Lost')` },
      ],
    },

    accountIdCountDistinctCopyCopy: {
      sql: `${accountId}`,
      type: 'count_distinct',
      title: 'Total Accounts',
      meta: { groupLabel: 'Metric' },
    },

    winRatio: {
      sql: `CASE WHEN (${wonOpps} + ${lostOpps}) = 0 THEN NULL ELSE ${wonOpps} / (${wonOpps} + ${lostOpps}) END`,
      type: 'number',
      title: 'Win Ratio',
      description: '% Win Ratio: # Opps Won / # Opps Closed',
      meta: { groupLabel: 'Metric', format: 'percent_2' },
    },

    accountWinRate: {
      sql: `CASE WHEN ${accountIdCountDistinctCopy} = 0 THEN NULL ELSE ${accountIdCountDistinct} / ${accountIdCountDistinctCopy} END`,
      type: 'number',
      title: 'Account Win Rate',
      meta: { groupLabel: 'Metric', format: 'percent_2' },
    },

    opps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'Opps',
      description: '# Opps: Count Unique Opportunity ID',
      meta: { groupLabel: 'Metric' },
    },

    lsos: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'LSOs',
      description: '# LSOs: Count Unique Opportunity ID for "Proposal" stage.',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${proposalNegotiationDate} IS NOT NULL` },
      ],
    },

    sqos: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'SQOs',
      description: '# SQOs: Count Unique Opportunity ID for Sales Qualified stage and beyond.',
      meta: { groupLabel: 'Metric' },
      filters: [
        {
          sql: `${stageName} IN ('Closed Lost', 'Closed Won', 'Evaluation', 'Mutual Agreement', 'Onboarding', 'Sales Qualified', 'Proposal \ Negotiation')`,
        },
      ],
    },

    sqoWonRate: {
      sql: `CASE WHEN ${sqos} = 0 THEN NULL ELSE ${wonOpps} / ${sqos} END`,
      type: 'number',
      title: 'SQO > Won Rate',
      description: '# SQO > Win Rate: # Closed Won / # SQOs',
      meta: { groupLabel: 'Metric', format: 'percent_2' },
    },

    expectedMrrAverage: {
      sql: `${expectedMrr}*12`,
      type: 'avg',
      title: 'Avg Deal Size ARR',
      description: '# Avg Deal Size: Average of Expected MRR * 12 for Closed Won opportunities.',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${isWon} = true` },
      ],
    },

    multiProductWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'Multi-Product Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `${isMultiProduct} = true` },
      ],
    },

    percentMultiProductOpps: {
      sql: `CASE WHEN ${wonOpps} = 0 THEN NULL ELSE ${multiProductWonOpps} / ${wonOpps} END`,
      type: 'number',
      title: '% Multi-Product Won Opps',
      meta: { format: 'percent_2' },
    },

    eorWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'EOR Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'eor')` },
      ],
    },

    icWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'IC Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'ic')` },
      ],
    },

    engWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'ENG Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'eng')` },
      ],
    },

    gpWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'GP Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'gp')` },
      ],
    },

    itWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'IT Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'it')` },
      ],
    },

    mobWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'MOB Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'mob')` },
      ],
    },

    peoWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'PEO Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'peo')` },
      ],
    },

    shdWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'SHD Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'cor')` },
      ],
    },

    uspWonOpps: {
      sql: `${opportunityId}`,
      type: 'count_distinct',
      title: 'USP Won Opps',
      meta: { groupLabel: 'Attach Rate' },
      filters: [
        { sql: `${isWon} = true` },
        { sql: `contains(${productCodeList}, 'usp')` },
      ],
    },

    eorAttachRate: {
      sql: `CASE WHEN ${wonOpps} = 0 THEN NULL ELSE ${eorWonOpps} / ${wonOpps} END`,
      type: 'number',
      title: 'EOR Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    icAttachRate: {
      sql: `CASE WHEN ${wonOpps} = 0 THEN NULL ELSE ${icWonOpps} / ${wonOpps} END`,
      type: 'number',
      title: 'IC Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    engAttachRate: {
      sql: `CASE WHEN ${wonOpps} = 0 THEN NULL ELSE ${engWonOpps} / ${wonOpps} END`,
      type: 'number',
      title: 'Eng Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    gpAttachRate: {
      sql: `CASE WHEN ${wonOpps} = 0 THEN NULL ELSE ${gpWonOpps} / ${wonOpps} END`,
      type: 'number',
      title: 'GP Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    itAttachRate: {
      sql: `CASE WHEN ${wonOpps} = 0 THEN NULL ELSE ${itWonOpps} / ${wonOpps} END`,
      type: 'number',
      title: 'IT Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    mobAttachRate: {
      sql: `CASE WHEN ${CUBE.wonOpps} = 0 THEN NULL ELSE ${CUBE.mobWonOpps} / ${CUBE.wonOpps} END`,
      type: 'number',
      title: 'MOB Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    peoAttachRate: {
      sql: `CASE WHEN ${CUBE.wonOpps} = 0 THEN NULL ELSE ${CUBE.peoWonOpps} / ${CUBE.wonOpps} END`,
      type: 'number',
      title: 'PEO Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    shdAttachRate: {
      sql: `CASE WHEN ${CUBE.wonOpps} = 0 THEN NULL ELSE ${CUBE.shdWonOpps} / ${CUBE.wonOpps} END`,
      type: 'number',
      title: 'SHD Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    uspAttachRate: {
      sql: `CASE WHEN ${CUBE.wonOpps} = 0 THEN NULL ELSE ${CUBE.uspWonOpps} / ${CUBE.wonOpps} END`,
      type: 'number',
      title: 'USP Attach Rate',
      meta: { groupLabel: 'Attach Rate', format: 'percent_2' },
    },

    sqosCreatedByAe: {
      sql: `${CUBE.opportunityId}`,
      type: 'count_distinct',
      title: 'SQOs created by Sales Rep',
      description: 'Sales Qualified Opportunities created by an AE.',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${CUBE.stageName} IN ('Closed Lost', 'Closed Won', 'Evaluation', 'Mutual Agreement', 'Onboarding', 'Sales Qualified', 'Proposal \\ Negotiation')` },
        { sql: `${CUBE.qualifyingHorseman} = 'AE'` },
      ],
    },

    mrrCreatedByAe: {
      sql: `${CUBE.expectedMrr}*12`,
      type: 'sum',
      title: 'ARR created by AE',
      description: '$ ARR Gen by Sales Rep for opportunities with Qualifying Horsemen = "AE".',
      meta: { groupLabel: 'Metric' },
      filters: [
        { sql: `${CUBE.stageName} IN ('Closed Lost', 'Closed Won', 'Evaluation', 'Mutual Agreement', 'Onboarding', 'Sales Qualified', 'Proposal \\ Negotiation')` },
        { sql: `${CUBE.qualifyingHorseman} = 'AE'` },
      ],
    },

    firstOppCreatedDate: {
      sql: `${CUBE.opportunityCreatedAt}`,
      type: 'min',
      title: 'First Opp Created Date',
      meta: { groupLabel: 'Dates' },
    },

    firstSqoDate: {
      sql: `${CUBE.salesQualifiedDate}`,
      type: 'min',
      title: 'First SQO Date',
      meta: { groupLabel: 'Dates' },
    },

    firstLsoDate: {
      sql: `${CUBE.proposalNegotiationDate}`,
      type: 'min',
      title: 'First LSO Date',
      meta: { groupLabel: 'Dates' },
    },

    firstClosedWonDate: {
      sql: `${CUBE.opportunityWonDate}`,
      type: 'min',
      title: 'First Closed Won Date',
      meta: { groupLabel: 'Dates' },
    },
  },
});