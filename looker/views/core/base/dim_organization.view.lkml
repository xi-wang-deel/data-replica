view: dim_organization {

  derived_table: {
    sql:
        select *
        from
        -- if dev -- dev_analytics.core.dim_organization
        -- if prod -- analytics.core.dim_organization

        where
            total_contracts_ever > 0  -- in BI show only organizations with at least 1 contract or SF account
            or account_id is not null
            or is_deel_it_enabled  -- Historic Hofy customers won't have contracts but still have revenue
        ;;
  }

  drill_fields: [id]

####################################
####################################
#----Sets----#
####################################
####################################

  set: standard_organization_drill {
    fields: [id, legal_company_name, company_name, csm, account_owner, sum_mrr, admin_org_link]
  }

####################################
####################################
#----dimension----#
####################################
####################################
#{

##################
#----IDs----#
##################
#{

  dimension: id {
    primary_key: yes
    type: number
    hidden: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_id {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    link: {
      label: "View Client Intelligence Hub"
      url: "https://admin.deel.network/client-intelligence-hub/{{ organization_id }}"
    }
  }

  dimension: client_intelligence_hub_link {
    group_label: "1) Organization Dimensions"
    type: string
    sql: 'Client Intelligence Hub Link' ;;
     link: {
      label: "View Client Intelligence Hub"
      url: "https://admin.deel.network/client-intelligence-hub/{{ organization_id }}"
      }
  }

  dimension: organization_uuid {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_UUID" ;;
  }

  dimension: account_id {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: owner_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: sf_onboarding_manager_id {
    group_label: "Onboarding details"
    hidden: yes
    type: string
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_ID" ;;
  }

  dimension: csm_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: sdr_owner_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    sql: ${TABLE}."SDR_OWNER_ID" ;;
  }

  dimension: deel_it_sdr_account_owner_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    description: "SDR Account Owner ID from salesforce for Deel IT (Hofy)"
    sql: ${TABLE}."DEEL_IT_SDR_ACCOUNT_OWNER_ID" ;;
  }

  dimension: deel_it_solutions_consultant_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    description: "Solution Consultant ID from salesforce for Deel IT (Hofy)"
    sql: ${TABLE}."DEEL_IT_SOLUTIONS_CONSULTANT_ID" ;;
  }

  dimension: mobility_sdr_account_owner {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Name of the account's mobility SDR owner in Salesforce"
    sql: ${TABLE}.mobility_sdr_account_owner ;;
  }

  dimension: mobility_sdr_account_owner_email {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Email of the account's mobility SDR owner in Salesforce"
    sql: ${TABLE}.mobility_sdr_account_owner_email ;;
  }

  dimension: organization_payment_terms_id {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_PAYMENT_TERMS_ID" ;;
  }

  dimension: slack_channel_id {
    group_label: "1) Organization Dimensions"
    description: "Slack channel id with client, this comes directly from the product, located in the admin organization profile page"
    type: string
    sql: ${TABLE}.slack_channel_id ;;
  }

  dimension: hris_solutions_consultant_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    description: "Solution Consultant ID from salesforce for Deel IT (Hofy)"
    sql: ${TABLE}.hris_solutions_consultant_id ;;
  }

#}

##################
#----Strings----#
##################
#{

  dimension: organization_admin_emails {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ADMIN_EMAILS" ;;
  }

  dimension: organization_admin_user_ids {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ADMIN_USER_IDS" ;;
    description: "List of user IDs of all organization admin profiles."
  }

  dimension: team_manager_emails {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."TEAM_MANAGER_EMAILS" ;;
  }

  dimension: account_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: account_owner {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER" ;;
  }

  dimension: account_owner_email {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER_EMAIL" ;;
  }

  dimension: deel_it_csm_owner {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."DEEL_IT_CSM_OWNER" ;;
  }

  dimension: deel_it_csm_email {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."DEEL_IT_CSM_EMAIL" ;;
  }

  dimension: account_owner_region {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}.account_owner_region ;;
    description: "The region (region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: account_owner_sub_region {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}.account_owner_sub_region ;;
    description: "The sub_region (sub_region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: account_owner_segment {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}.account_owner_segment ;;
    description: "The segment (segment_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: account_owner_manager_name {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}.account_owner_manager_name ;;
    description: "The Manager (manager_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }
  dimension: company_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: legal_company_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }

  dimension: legal_company_name_clean {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME_CLEAN" ;;
  }

  dimension: headquarters_country {
    group_label: "1) Organization Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}.headquarters_country ;;
    description: "headquarters country code given by the client during signup"
  }

  dimension: domain {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: website {
    group_label: "1) Organization Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  dimension: company_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: billing_country_code {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_country_code {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_province {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_PROVINCE" ;;
  }

  dimension: legal_entity_city {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_CITY" ;;
  }

  dimension: source {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: company_size {
    group_label: "1) Organization Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    group_label: "1) Organization Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: account_csm_segment {
    group_label: "1) Organization Dimensions"
    type: string
    description: "This is a field for CS team to tier/segment accounts based on ARR and company size."
    sql: ${TABLE}."ACCOUNT_CSM_SEGMENT" ;;
    alias: [organization.csm_tier, dim_organization.csm_tier]
  }

  dimension: industry {
    group_label: "1) Organization Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: alliance_manager {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ALLIANCE_MANAGER" ;;
  }

  dimension: alliance_account_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ALLIANCE_ACCOUNT_NAME" ;;
  }

  dimension: csm {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: sdr_owner {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."SDR_OWNER" ;;
  }

  dimension: deel_it_sdr_owner {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Deel IT (Hofy) SDR Account Owner Name from salesforce user"
    sql: ${TABLE}."DEEL_IT_SDR_OWNER" ;;
  }

  dimension: deel_it_solutions_consultant {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Deel IT (Hofy) Solution Consultant Name from salesforce user"
    sql: ${TABLE}."DEEL_IT_SOLUTION_CONSULTANT" ;;
  }

  dimension: credit_control_email {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CREDIT_CONTROL_EMAIL" ;;
  }

  dimension: sf_onboarding_manager_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_NAME" ;;
  }

  dimension: sf_onboarding_status {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."SF_ONBOARDING_STATUS" ;;
  }

  dimension: sf_stage {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."SF_STAGE" ;;
  }

  dimension: main_poc_territory {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."MAIN_POC_TERRITORY" ;;
  }

  dimension: poc_first_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_FIRST_NAME" ;;
  }

  dimension: poc_last_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_LAST_NAME" ;;
  }

  dimension: poc_email {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_EMAIL" ;;
  }

  dimension: poc_phone_number {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_PHONE_NUMBER" ;;
  }

  dimension: poc_full_names_list {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}.poc_full_names_list ;;
    description: "List of full names of the official organization POCs."
  }

  dimension: poc_emails_list {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}.poc_emails_list ;;
    description: "List of emails of the official organization POCs."
  }

  dimension: financial_poc_email {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."FINANCIAL_POC_EMAIL" ;;
  }

  dimension: financial_poc_full_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."FINANCIAL_POC_FULL_NAME" ;;
  }

  dimension: peo_hrx_manager_full_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}.peo_hrx_manager_full_name ;;
  }

  dimension: peo_hrx_manager_email {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}.peo_hrx_manager_email ;;
  }

  dimension: csm_email {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CSM_EMAIL" ;;
  }

  dimension: sdr_owner_email {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."SDR_OWNER_EMAIL" ;;
  }

  dimension: hris_solutions_consultant_name {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Name of the account's HRIS Solution Consultant in Salesforce"
    sql: ${TABLE}.hris_solutions_consultant_name ;;
  }

  dimension: hris_solutions_consultant_email {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Email of the account's HRIS Solution Consultant in Salesforce"
    sql: ${TABLE}.hris_solutions_consultant_email ;;
  }

   dimension: account_tags {
    group_label: "1) Organization Dimensions"
    type: string
    description: "Account tag Salesforce"
    sql: ${TABLE}.account_tags ;;
  }

  dimension: account_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: marketing_channel_first {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_CHANNEL_FIRST" ;;
  }

  dimension: marketing_channel_last {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_CHANNEL_LAST" ;;
  }

  dimension: partner_ref_code {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: account_access_email_chain {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ACCOUNT_ACCESS_EMAIL_CHAIN" ;;
  }

  dimension: account_owner_management_email_chain {
  group_label: "1) Organization Dimensions"
  type: string
  sql: ${TABLE}.account_owner_management_email_chain ;;
  }

  dimension: csm_management_email_chain {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_management_email_chain ;;
  }

  dimension: is_in_current_user_management_route {
    group_label: "1) Organization Dimensions"
    type: yesno
    sql: contains(${account_access_email_chain}, '{{ _user_attributes["email"] }}') ;;
  }

  dimension: is_account_owner_in_current_user_management_route {
    group_label: "1) Organization Dimensions"
    type: yesno
    sql: contains(${account_owner_management_email_chain}, '{{ _user_attributes["email"] }}') ;;
  }

  dimension: is_csm_in_current_user_management_route {
    group_label: "1) Organization Dimensions"
    type: yesno
    sql: contains(${csm_management_email_chain}, '{{ _user_attributes["email"] }}') ;;
  }


  dimension: netx_description {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."NETX_DESCRIPTION";;
    description: "Description of the payment terms, example Net 30, Net 15."
  }

  dimension: netx_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."NETX_TYPE" ;;
    description: "To indicate the type of payment terms set."
  }

  dimension: netx_fee {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."NETX_FEE" ;;
    description: "Fee (percentage) of the applied payment term."
  }

  dimension: churn_predicted_probability {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.churn_predicted_probability ;;
    description: "Prediction whether an organization is going to churn in an upcoming month, either 1 or 0 (not a probability anymore)"
  }

  dimension: churn_predicted_at {
    group_label: "1) Organization Dimensions"
    type: date_time
    sql: ${TABLE}.churn_predicted_at ;;
    description: "Timestamp that the predicted churn status was recorded in our database"
  }

  dimension: eor_early_invoice_currency {
    group_label: "1) Organization Dimensions"
    description: "Currency enabled for Early invoicing in EOR clients"
    type: string
    sql: ${TABLE}."EOR_EARLY_INVOICE_CURRENCY" ;;
  }

  dimension: is_eor_early_invoice_enabled {
    group_label: "2) Organization Booleans"
    description: "Whether the organization has early invoices enabled for its EOR employees"
    type: yesno
    sql: ${TABLE}.is_eor_early_invoice_enabled ;;
  }

  dimension: is_eor_amendment_approval_invitation_enabled {
    group_label: "2) Organization Booleans"
    description: "Flag indicating if Invitations are enabled for EOR Amendment Approval for the organization"
    type: yesno
    sql: ${TABLE}.is_eor_amendment_approval_invitation_enabled ;;
  }

  dimension: is_eor_ea_library_enabled {
    group_label: "2) Organization Booleans"
    description: "Flag indicating if the EOR EA Library is enabled for the organization"
    type: yesno
    sql: ${TABLE}.is_eor_ea_library_enabled ;;
  }

  dimension: is_earned_wage_access_enabled {
    group_label: "2) Organization Booleans"
    description: "True if the organization has enabled Earned Wage Access"
    type: yesno
    sql: ${TABLE}.is_earned_wage_access_enabled ;;
  }

  dimension_group: eor_early_invoice_enabled {
    description: "Time when EOR Early Invoices were enabled for the organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.eor_early_invoice_enabled_at ;;
  }

  dimension: screening_status {
    group_label: "1) Organization Dimensions"
    description: "Indicates the screening result of the organization"
    type: string
    sql: ${TABLE}."SCREENING_STATUS" ;;
  }

  dimension: slack_channel_name {
    group_label: "1) Organization Dimensions"
    description: "Slack Channel Name associated with the organization's Slack Channel ID"
    type: string
    sql: ${TABLE}.slack_channel_name ;;
  }

  dimension: line_item_approval_policy_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.line_item_approval_policy_type ;;
    description: "Shows the type of approval policy the organization has for the line item approval. Can be custom, default or null."
  }

  dimension: has_contract_creation_approval_policy {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_contract_creation_approval_policy ;;
    description: "True if the organization has created approval policy for contract creation"
  }

  dimension: has_ats_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_ats_enabled ;;
    description: "True if the organization has ATS enabled"
  }

  dimension: contract_creation_approval_policy_status {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.contract_creation_approval_policy_status ;;
    description: "Shows the status of the approval policies for contract creation.
    Required: if all new created contract will require to be approved with the approval policy created."
  }

  dimension: expected_csm_client_segment {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.expected_csm_client_segment ;;
    description: "Field set from Salesforce before csm segment calculation, values are the following: SMB L1, MM L3, SMB L2, MM L1, SMB - Pooled Scale, SMB L3, MM L2 or ENT L3."
  }

  dimension: tag_name_list {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.tag_name_list ;;
    description: "List of all admin tag names"
  }

#}

##################
#----Numbers----#
##################
#{

  ##################
  #----General----#
  #{

  dimension: age_in_months {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."ORG_AGE_IN_MONTHS" ;;
    description: "Time since Organizations' First Payment to Deel"
  }

  dimension: expected_contractors {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."SUM_EXPECTED_CONTRACTORS" ;;
  }

  dimension: expected_shield {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."SUM_EXPECTED_SHIELD" ;;
  }

  dimension: expected_ftes {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."SUM_EXPECTED_FTES" ;;
  }

  dimension: netx_days_until_payment_due {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."NETX_DAYS_UNTIL_PAYMENT_DUE" ;;
    description: "To indicate total days until a client payment becomes due, example having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel."
  }

  dimension: number_custom_documents {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."NUM_CUSTOM_DOCUMENTS" ;;
    description: "Number of times the organization has created a custom document using the tool created by the onboarding team"
  }

  dimension: late_payment_fee {
    group_label: "1) Organization Dimensions"
    type: number
    value_format_name: percent_4
    sql: ${TABLE}."PAYMENT_SETTINGS_LATE_PAYMENT_FEE" / 100.0 ;;
    description: "Late payment fee percent, from the 'Customized Fees' section in Admin. This is the percent we charge every day for a late payment. Data is only populated for clients where the late payment fee is different than the 'standard'/default fee that Deel charges."
  }

  dimension: milestone_reminder_due_days {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."MILESTONE_REMINDER_DUE_DAYS" ;;
    description: "Milestones due days reminder value"
  }

  dimension: payg_reminder_due_days {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."PAYG_REMINDER_DUE_DAYS" ;;
    description: "Pay as you go due days reminder value"
  }

  dimension: count_entities {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.count_entities ;;
    description: "Number of org entities"
  }

  dimension: count_cdd_entities {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.count_cdd_entities ;;
    description: "Number of org entities that have gone through the CDD process"
  }

  dimension: count_cdd_approved_entities {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.count_cdd_approved_entities ;;
    description: "Number of org entities that have passed the CDD process"
  }

  dimension: deel_it_agreement_id {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.deel_it_agreement_id ;;
    description: "Id of associated File of the Deel IT agreement"
  }

  dimension: deel_it_activated_by_id {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.deel_it_activated_by_id ;;
    description: "User id of the person that activated Deel IT, reference to the user table"
  }

  dimension: deel_it_status {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.deel_it_status ;;
    description: "Status of the deel it (pending_sync, enabled, disabled)"
  }

  dimension: multiple_signatures {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.multiple_signatures ;;
    description: "Shows the status of the multiple signatories (IC contracts requiring more than 1 client signature) feature from the org settings.
    Disabled: toggle is off in the org settings for this feature
    Required: toggle is on and multiple signatories are required for all contracts within this org.
    Optional: toggle is on but multiple signatories are optional to be added to the contract within this org."
  }

  dimension_group: deel_it_activated_at {
    group_label: "1) Organization Dimensions"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deel_it_activated_at ;;
    description: "Timestamp identifying when Deel IT was activated"
  }

  dimension_group: first_contract_activated_at {
    group_label: "1) Organization Dimensions"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_contract_activated_at ;;
    description: "Timestamp when the first contract of the organization got activated"
  }

  dimension: credit_score_probability {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."CREDIT_SCORE_PROBABILITY" ;;
    description: "Prediction whether an organization will not pay the invoice in the next 3 months. Value between 0 and 1. Is visible only for deel admins"
  }

  dimension: credit_score {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."CREDIT_SCORE" ;;
    description: "The credit score that deel admins assign for the given organization. Is visible only for deel admins"
  }

  dimension: credit_control_tags_list {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CREDIT_CONTROL_TAGS_LIST" ;;
    description: "A list of human readable tag labels"
  }

  dimension: days_since_earliest_overdue_plugins_invoice_due_date {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.days_since_earliest_overdue_plugins_invoice_due_date ;;
    description: "Number of days since the given org's first plugins pending invoice due date."
  }

  dimension: total_workforce_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce"
    sql: ${TABLE}.total_workforce ;;
  }

  dimension: total_workforce_nam_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - NAM"
    sql: ${TABLE}.total_workforce_nam ;;
  }

  dimension: total_workforce_emea_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - EMEA"
    sql: ${TABLE}.total_workforce_emea ;;
  }

  dimension: total_workforce_latam_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - LATAM"
    sql: ${TABLE}.total_workforce_latam ;;
  }

  dimension: total_workforce_apac_d {
    group_label: "Workforce Size"
    type: number
    label: "# Total Workforce - APAC"
    sql: ${TABLE}.total_workforce_apac ;;
  }

  dimension: median_hours_to_onboard_deel_talent {
    group_label: "Deel Talent Size"
    type: number
    sql: ${TABLE}.median_hours_to_onboard_deel_talent ;;
    description: "Median time from client first draft job submission to Talent partner match"
  }

  dimension: is_active_deel_talent_partner {
    group_label: "Deel Talent Size"
    type: yesno
    sql: ${TABLE}.is_active_deel_talent_partner ;;
    description: "Boolean showing whether the given org is an active talent partner in deel talent."
  }
  #}

  ##################
  #----Contracts----#
  #{

  dimension: total_contracts_ever {
    group_label: "3) Contract Dimensions"
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTS_EVER" ;;
  }

  dimension: total_eor_contracts_ever {
    group_label: "3) Contract Dimensions"
    type: number
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_EVER" ;;
  }

  dimension: total_bgc_contracts_ever {
    group_label: "3) Contract Dimensions"
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTS_EVER_W_BGC" ;;
  }

  dimension: pctg_contracts_with_bgc {
    group_label: "3) Contract Dimensions"
    type: number
    value_format_name: percent_1
    sql: ${total_bgc_contracts_ever} / ${total_contracts_ever} ;;
  }

  dimension: total_contracts_active {
    description: "Total number of active contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
  }

  dimension: eor_contracts_active {
    description: "Total number of active contracts, only for EOR contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE" ;;
  }

  dimension: eor_contracts_active_with_mobility {
    description: "Total number of active contracts, only for EOR contracts with Mobility service"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE_WITH_MOBILITY" ;;
  }

  dimension: peo_contracts_active {
    description: "Total number of active contracts, only for PEO contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_PEO_CONTRACTS_ACTIVE" ;;
  }

  dimension: milestone_contracts_active {
    description: "Total number of active contracts, only for milestone contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_MILESTONE_CONTRACTS_ACTIVE" ;;
  }

  dimension: fixed_contracts_active {
    description: "Total number of active contracts, only for ongoing_time_based contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_FIXED_CONTRACTS_ACTIVE" ;;
  }

  dimension: payg_contracts_active {
    description: "Total number of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_PAYG_CONTRACTS_ACTIVE" ;;
  }

  dimension: shielded_contracts_active {
    description: "Total number of active contracts, only for shielded contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_SHIELDED_CONTRACTS_ACTIVE" ;;
  }

  dimension: gp_contracts_active {
    description: "Total number of active contracts, only for Global Payroll contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_GP_CONTRACTS_ACTIVE" ;;
  }

  dimension: hris_contracts_active {
    group_label: "3) Contract Dimensions"
    description: "Total number of active contracts, only for HRIS contracts"
    type: number
    value_format: "0.00"
    sql:  ${TABLE}.count_hris_contracts_active ;;
  }

  dimension: premium_contracts_active {
    group_label: "3) Contract Dimensions"
    description: "Total number of active contracts, only for Premium IC contracts"
    type: number
    value_format: "0.00"
    sql:  ${TABLE}.count_total_contracts_active_w_premium ;;
  }

  dimension: contracts_active_w_visa {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
  }

  dimension: number_of_equities {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_EQUITIES" ;;
  }

  dimension: number_of_profiles_with_equity {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_PROFILES_W_EQUITY" ;;
  }

  dimension: count_profiles_eligible_for_equity {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}.count_profiles_eligible_for_equity ;;
  }

  dimension: hris_not_lw_contracts_active {
    group_label: "3) Contract Dimensions"
    description: "Total number of active contracts, only for HRIS workers excluding those with lightweight UI"
    type: number
    value_format: "0.00"
    sql:  ${TABLE}."COUNT_HRIS_NOT_LW_CONTRACTS_ACTIVE" ;;
  }

  #}

  ##################
  #----Revenue----#
  #{

  dimension: saas_revenue_latest_6months {
    group_label: "4) Revenue Dimensions"
    type: number
    sql: ${TABLE}."SAAS_REVENUE_LATEST_6MONTHS";;
    value_format_name: usd
    description: "saas revenue in past 6months"
  }

  dimension: latest_revenue_saas_diff {
    group_label: "4) Revenue Dimensions"
    description: "Change in realized SaaS revenue during the last two completed months"
    type: number
    value_format_name: usd
    sql: ${TABLE}.latest_revenue_saas_diff ;;
  }

  dimension: latest_revenue_saas_change {
    group_label: "4) Revenue Dimensions"
    description: "Percent (%) change in realized SaaS revenue during the last two completed months"
    type: number
    value_format_name: percent_2
    sql: ${TABLE}.latest_revenue_saas_change ;;
  }


  dimension: latest_revenue_change {
    group_label: "4) Revenue Dimensions"
    description: "Percent (%) change in realized revenue (all streams) during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited."
    type: number
    value_format_name: percent_2
    sql:  ${TABLE}.latest_revenue_change ;;
  }

  dimension: last_month_revenue {
    group_label: "4) Revenue Dimensions"
    description: "Revenue recorded in the last completed month, including all streams"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue ;;
  }

  dimension: last_month_revenue_gp {
    group_label: "4) Revenue Dimensions"
    description: "Revenue recorded in the last completed month, including only Global Payroll revenue category"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_gp ;;
  }

  dimension: last_month_revenue_peo {
    group_label: "4) Revenue Dimensions"
    description: "Revenue recorded in the last completed month, including only PEO revenue category"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_peo ;;
  }

  dimension: last_month_revenue_saas {
    group_label: "4) Revenue Dimensions"
    description: "Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_saas ;;
  }

  dimension: last_month_revenue_non_saas {
    group_label: "4) Revenue Dimensions"
    description: "Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_non_saas ;;
  }

  dimension: total_revenue {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue over an organization's existence. Includes all revenues streams"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue ;;
  }

  dimension: total_revenue_saas {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for revenue steams where is_saas is true, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_saas ;;
  }

  dimension: total_revenue_eor {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for EOR revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_eor ;;
  }

  dimension: total_revenue_contractor {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for Contractor Fees revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_contractor ;;
  }

  dimension: total_revenue_shield {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for Shield revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_shield ;;
  }

  dimension: total_revenue_gp {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for Global Payroll revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_gp ;;
  }

  dimension: total_revenue_peo {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for PEO revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_peo ;;
  }

  dimension: total_revenue_other {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_other ;;
  }

  #}

  ##################
  #----MRR----#
  #{

  dimension: account_initial_mrr {
    description: "The initial MRR agreed for the account when they became a customer of Deel"
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}.account_initial_mrr ;;
  }

  dimension: mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month"
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_MRR" ;;
  }

  dimension: eor_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_EOR_MRR" ;;
  }


  dimension: milestone_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for Milestone IC contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_MILESTONE_MRR" ;;
  }


  dimension: fixed_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for fixed IC contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_FIXED_MRR" ;;
  }

  dimension: payg_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for PAYG IC contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_PAYG_MRR" ;;
  }

  dimension: shield_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_SHIELD_MRR" ;;
  }

  dimension: other_mrr {
    group_label: "5) MRR Dimensions"
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts. "
    type: number
    value_format_name: usd
    sql:  ${TABLE}.sum_other_mrr ;;
  }

  #}

  ##################
  #----ARR----#
  #{


  dimension: total_arr {
    group_label: "6) ARR Dimensions"
    description: "Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12."
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr ;;
  }

  dimension: total_arr_saas {
    group_label: "6) ARR Dimensions"
    description: "Annual recurring revenue where the revenue stream has is_saas as true"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr_saas ;;
  }

  dimension: total_arr_non_saas {
    group_label: "6) ARR Dimensions"
    description: "Annual recurring revenue where the revenue stream has is_saas as false"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr_non_saas ;;
  }

  #}

  ##################
  #----ARR----#
  #{

  dimension: count_eor_overdue_invoices {
    group_label: "7) Invoice Dimensions"
    description: "Total number of overdue invoices for EOR contracts"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.count_eor_overdue_invoices ;;
  }

  dimension: total_eor_overdue_invoices_amount {
    group_label: "7) Invoice Dimensions"
    description: "Total overdue amount in USD for EOR contracts"
    type: number
    value_format_name: usd
    sql: ${TABLE}.total_eor_overdue_invoices_amount ;;
  }

  #}

#}

##################
#----Booleans----#
##################
#{

  dimension: was_organization_payable_last_month {
    group_label: "2) Organization Booleans"
    description: "Returns TRUE when an organization is considered payable in the previous completed month."
    type: yesno
    sql: ${TABLE}."WAS_ORGANIZATION_PAYABLE_LAST_MONTH" ;;
  }

  dimension: is_deel_inc {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: iff(${TABLE}."LEGAL_COMPANY_NAME_CLEAN" = 'Deel Inc', true, false) ;;
  }

  dimension: is_fake_org {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_FAKE_ORG" ;;
  }

  dimension: is_offboarding_fee_waived {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_OFFBOARDING_FEE_WAIVED" ;;
  }

  dimension: is_ea_redlining_allowed {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EA_REDLINING_ALLOWED" ;;
  }


  dimension: is_tier_four_release {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_TFOUR_RELEASE" ;;
  }

  dimension: is_churn {
    group_label: "2) Organization Booleans"
    label: "Is Organization Churned"
    description: "Returns TRUE when the the last_saas_revenue_date for an organization is more than 2 month ago"
    type:  yesno
    sql: ${TABLE}."IS_CHURN" ;;
  }

  dimension: is_ea_review_allowed {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EA_REVIEW_ALLOWED" ;;
    description: "Whether reviewing the EA before sending to the employee is allowed or not"
  }

  dimension: ea_review_default_value {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EA_REVIEW_DEFAULT_VALUE" ;;
    description: "Default boolean value as to whether reviewing the EA before sending to the employee is allowed or not"
  }

  dimension: is_eor_amendments_v2_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EOR_AMENDMENTS_V2_ENABLED" ;;
    description: "Boolean value showing whether or not Amendments V2 is enabled for the organization"
  }

  dimension: has_entity_in_nam {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ENTITY_IN_NAM" ;;
    description: "Boolean to check if the organization has an entity in Canada or the US"
  }

  dimension: has_active_order_form {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_ORDER_FORM" ;;
    description: "Organization has an active order form today (current_date is between the start and end date one of the org's order form)"
  }

  dimension: has_active_or_signed_order_form {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_OR_SIGNED_ORDER_FORM" ;;
    description: "Organization either has an active order form today, or the order form is already signed and the start date is in the future"
  }

## Product Activation Booleans
  dimension: has_api_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_API_ENABLED" ;;
    description: "True if organization has API feature enabled on Platform"
  }

  dimension: is_eor_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: coalesce(${eor_contracts_active} > 0, false) ;;
    description: "True if organization has at least 1 EOR contract active."
  }

  dimension: is_ic_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: coalesce(${ic_contracts_active} > 0, false) ;;
    description: "True if organization has at least 1 IC contract active."
  }

  dimension: is_premium_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: coalesce(${premium_contracts_active} > 0, false) ;;
    description: "True if organization has at least 1 Premium contract active."
  }

  dimension: has_insights_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_INSIGHTS_ENABLED" ;;
    description: "True if organization has Deel Insights feature enabled on Platform"
  }

  dimension: is_deel_hr_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_HR_ENABLED" ;;
    description: "True if organization has Deel HR enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_global_payroll_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_GLOBAL_PAYROLL_ENABLED" ;;
    description: "True if organization has Global Payroll enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_engage_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_ENGAGE_ENABLED" ;;
    description: "True if organization has Deel Engage enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_engage_learning_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_ENGAGE_LEARNING_ENABLED" ;;
    description: "True if organization has Deel Engage Learning enabled, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_engage_performance_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_ENGAGE_PERFORMANCE_ENABLED" ;;
    description: "True if organization has Deel Engage Performance enabled, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_engage_career_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_ENGAGE_CAREER_ENABLED" ;;
    description: "True if organization has Deel Engage Career enabled, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_engage_survey_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_ENGAGE_SURVEY_ENABLED" ;;
    description: "True if organization has Deel Engage Survey enabled, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_peo_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_PEO_ENABLED" ;;
    description: "True if organization has Deel PEO enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_shield_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD_ENABLED" ;;
    description: "True if organization has Deel Shield enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_usp_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_USP_ENABLED" ;;
    description: "TRUE If the organization has at least one entity with USP (embedded payroll) enabled"
  }

  dimension: has_equity {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_EQUITY" ;;
    description: "True if organization has granted equity to at least one employee"
  }

  dimension: is_gp_enabled_old {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${gp_contracts_active} > 0 ;;
    description: "True if the organization has active GP contract(s)."
  }

  dimension: is_deel_it_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_IT_ENABLED" ;;
    description: "True if the organization has active Deel IT (Hofy)."
  }


  dimension: has_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_INTEGRATION" ;;
    description: "True if organization currently has 1+ integration that is not deleted, even if it has not been activated."
  }

  dimension: ever_had_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EVER_HAD_INTEGRATION" ;;
    description: "True if organization has ever had 1+ integration, even if it has not been activated or is deleted."
  }

  dimension: has_active_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_INTEGRATION" ;;
    description: "True if organization currently has 1+ activated integration that is not deleted."
  }

  dimension: has_active_hris_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_HRIS_INTEGRATION" ;;
    description: "True if organization currently has 1+ activated HRIS integration that is not deleted."
  }

  dimension: ever_had_active_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EVER_HAD_ACTIVE_INTEGRATION" ;;
    description: "True if organization has ever had 1+ activated integration, even if it is deleted."
  }

  dimension: ever_had_active_hris_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EVER_HAD_ACTIVE_HRIS_INTEGRATION" ;;
    description: "True if organization has ever had 1+ activated HRIS integration, even if it is deleted."
  }

  dimension: is_using_api {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_USING_API" ;;
    description: "True if the organization is using API."
  }

  dimension: has_early_invoice_processing {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_EARLY_INVOICE_PROCESSING" ;;
  }

  dimension: was_eor_healthcare_ever_offered {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."WAS_EOR_HEALTHCARE_EVER_OFFERED" ;;
  }

  dimension: is_net_payment_terms {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${organization_payment_terms_id} is not null ;;
    description: "True if organization has active Net payment terms."
  }

  dimension: is_trading_company {
    group_label: "2) Organization Booleans"
    type: yesno
    sql:  ${TABLE}."IS_TRADING_COMPANY" ;;
    description: "Flag responsible to define trading companies using Trading Firm TM tag. Trading companies had contracts canceled in September23."
  }

  dimension: deel_hr_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."DEEL_HR_ENABLED" ;;
  }

  dimension: is_org_equity_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org is an equity enabled org. This is only required for eor employees"
    sql: ${TABLE}."IS_ORG_EQUITY_ENABLED" ;;
  }

  dimension: is_hris_gender_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Gender field enabled."
    sql: ${TABLE}."IS_HRIS_GENDER_FIELD_ENABLED" ;;
  }

  dimension: is_hris_ethnicity_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Ethnicity field enabled."
    sql: ${TABLE}."IS_HRIS_ETHNICITY_FIELD_ENABLED" ;;
  }

  dimension: is_hris_neurodiversity_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Neurodiversity field enabled."
    sql: ${TABLE}."IS_HRIS_NEURODIVERSITY_FIELD_ENABLED" ;;
  }

  dimension: is_hris_pronouns_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Pronouns field enabled."
    sql: ${TABLE}."IS_HRIS_PRONOUNS_FIELD_ENABLED" ;;
  }

  dimension: is_hris_sexual_orientation_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Sexual Orientation field enabled."
    sql: ${TABLE}."IS_HRIS_SEXUAL_ORIENTATION_FIELD_ENABLED" ;;
  }

  dimension: is_hris_religious_beliefs_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Religious Beliefs field enabled."
    sql: ${TABLE}."IS_HRIS_RELIGIOUS_BELIEFS_FIELD_ENABLED" ;;
  }

  dimension: is_hris_veteran_status_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Veteran Status field enabled."
    sql: ${TABLE}."IS_HRIS_VETERAN_STATUS_FIELD_ENABLED" ;;
  }

  dimension: is_hris_disability_status_field_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Disability Status field enabled."
    sql: ${TABLE}."IS_HRIS_DISABILITY_STATUS_FIELD_ENABLED" ;;
  }

  dimension: is_hris_direct_employee_payroll_data_collection_enabled{
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org has the HRIS Direct Employee Payroll Data Collection setting enabled."
    sql: ${TABLE}."IS_HRIS_DIRECT_EMPLOYEE_PAYROLL_DATA_COLLECTION_ENABLED" ;;
  }

  dimension: has_product_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in any product on the product of interest signup step."
    sql: ${TABLE}."HAS_PRODUCT_INTEREST" ;;
  }

  dimension: has_eor_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in eor on the product of interest signup step."
    sql: ${TABLE}."HAS_EOR_INTEREST" ;;
  }

  dimension: has_ic_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in ic on the product of interest signup step."
    sql: ${TABLE}."HAS_IC_INTEREST" ;;
  }

  dimension: has_gp_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in gp on the product of interest signup step."
    sql: ${TABLE}."HAS_GP_INTEREST" ;;
  }

  dimension: has_deel_hr_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in deel hr on the product of interest signup step."
    sql: ${TABLE}."HAS_DEEL_HR_INTEREST" ;;
  }

  dimension: has_engage_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in engage on the product of interest signup step."
    sql: ${TABLE}."HAS_ENGAGE_INTEREST" ;;
  }

  dimension: has_peo_interest {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org showed interest in PEO on the product of interest signup step."
    sql: ${TABLE}."HAS_PEO_INTEREST" ;;
  }

  dimension: is_contractor_payout_blocked {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Indicates if contractor payouts are blocked."
    sql: ${TABLE}."IS_CONTRACTOR_PAYOUT_BLOCKED" ;;
  }

  dimension: is_deposit_refund_blocked {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Indicates if deposit refunds are blocked."
    sql: ${TABLE}."IS_DEPOSIT_REFUND_BLOCKED" ;;
  }

  dimension: credit_score_prediction {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Prediction whether an organization will not pay the invoice in the next 3 months. Is visible only for deel admins."
    sql: ${TABLE}."CREDIT_SCORE_PREDICTION" ;;
  }

  dimension: was_seed_organization_used_in_survey {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."WAS_SEED_ORGANIZATION_USED_IN_SURVEY" ;;
    description: "True if the organization was in original list for Top Nav first release"
  }

  dimension: was_amplitude_organization_used_in_survey{
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."WAS_AMPLITUDE_ORGANIZATION_USED_IN_SURVEY" ;;
    description: "True if the organization has users that saw the new Top Nav feature in release"
  }

  dimension: has_enabled_milestone_due_date_reminder{
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ENABLED_MILESTONE_DUE_DATE_REMINDER" ;;
    description: "True if the organization enabled milestones due date email reminder"
  }

  dimension: has_enabled_payg_due_date_reminder{
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ENABLED_PAYG_DUE_DATE_REMINDER" ;;
    description: "True if the organization enabled pay as you go due date email reminder"
  }

  dimension: has_entities_w_gp_early_payouts_allowed {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_gp_early_payouts_allowed ;;
    description: "Signals if early payouts are allowed upon unpaid GP invoices"
  }

  dimension: has_entities_w_gp_notifications_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_gp_notifications_enabled ;;
    description: "Signals if notifications should be sent and shown when GP payouts are expected to be blocked"
  }

  dimension: has_entities_w_eor_early_payouts_allowed {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_eor_early_payouts_allowed ;;
    description: "Signals if early payouts are allowed upon unpaid EOR invoices"
  }

  dimension: has_entities_w_eor_notifications_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_eor_notifications_enabled ;;
    description: "Signals if notifications should be sent and shown when EOR payouts are expected to be blocked"
  }

  dimension: has_blocked_withdrawals_from_balance {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_blocked_withdrawals_from_balance ;;
    description: "To indicate if organisation has blocked withdrawals from balance"
  }

  dimension: is_written_off {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_written_off ;;
    description: "To indicate if organisation is written-off"
  }

  dimension: is_skip_severance_deposit_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_skip_severance_deposit_enabled ;;
    description: "When true severance deposit accrual is not applied to contracts under the organization no matter the country settings for this EOR"
  }

  dimension: is_skip_sensitive_severance_deposit_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_skip_sensitive_severance_deposit_enabled ;;
    description: "This is the same as skip_severance_deposit but applies to some high risk countries (DE, IT, MX, NL)"
  }

  dimension: is_support_enabled {
    group_label: "1) Organization Dimensions"
    description: "Returns True if support is enabled in the organization's specified Slack Channel"
    type: yesno
    sql: ${TABLE}.is_support_enabled ;;
  }

  dimension: is_auto_billing_enabled {
    group_label: "2) Organization Booleans"
    description: "Boolean flag representing if the auto billing feature is enabled on the organization"
    type: yesno
    sql: ${TABLE}.is_auto_billing_enabled ;;
  }

  dimension: is_verification_letter_settings_enabled {
    group_label: "2) Organization Booleans"
    description: "Returns True if the client has enabled the creation of verification letters for its employees"
    type: yesno
    sql: ${TABLE}.is_verification_letter_settings_enabled ;;
  }

  dimension: is_autopay_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_AUTOPAY_ENABLED" ;;
    description: "TRUE if organization has autobilling configuration with pull payment methods"
  }

  dimension: is_opted_out_of_reference_participation {
    group_label: "1) Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_OPTED_OUT_OF_REFERENCE_PARTICIPATION" ;;
    description: "Flag (opted_out_of_reference_participation_c) to identify whether the account opted out of reference participation. It is pulled from the Salesforce Account object."
  }

  dimension: is_eor_contract_onboarding_blocked {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EOR_CONTRACT_ONBOARDING_BLOCKED" ;;
    description: "To indicate if EOR contract onboarding is blocked for organization"
  }

  dimension: is_increasing_eor_spending_blocked {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_INCREASING_EOR_SPENDING_BLOCKED" ;;
    description: "To indicate if adding new EOR expenses and salary increase are blocked for organization"
  }

  dimension: is_gp_deposit_refunds_blocked {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_GP_DEPOSIT_REFUNDS_BLOCKED" ;;
    description: "To indicate if GP deposit refunds are blocked for organization"
  }

  dimension: collections_handover_reason {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."COLLECTIONS_HANDOVER_REASON" ;;
    description: "Reason of debt handover from CS team to Credit Control team"
  }

  dimension: compliance_review {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}.compliance_review ;;
    description: "Indicates if the organization has been reviewed by compliance team and approved/rejected"
  }

  dimension: has_mandatory_overdue_fee {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_mandatory_overdue_fee ;;
    description: "Indicates if, currently, payment of overdue fee invoices are mandatory for the organization during the payment flow"
  }

  dimension: is_whitelabel_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_whitelabel_enabled ;;
    description: "Boolean whether the whitelabel feature is enabled.
      Whitelabel is about offering aspects of the Deel platform whitelabelled, enabling staffing agencies, talent marketplaces, and enterprises to quickly offer global employment capabilities to their clients."
  }

  dimension: has_reseller_tag {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_reseller_tag ;;
    description: "Boolean, whether the organization has reseller tag in the admin platform."
  }

  dimension: has_paid_all_first_invoices_ontime {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean indicating if all first invoices were paid on time."
    sql: ${TABLE}.has_paid_all_first_invoices_ontime ;;
  }

  dimension: has_paygroup_tag {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.has_paygroup_tag ;;
    description: "Boolean, whether the organization has pay group customer tag in the admin platform."
  }

  dimension: is_workforce_planning_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_workforce_planning_enabled ;;
    description: "Boolean, whether the organization has Workforce Planning currently enabled."
  }

#}

##################
#----Dates----#
##################
#{

  dimension_group: first_deposit {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_DEPOSIT_DATE" ;;
  }

  dimension_group: first_payment_due {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_payment {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: crediting_window_start {
    description: "Start of the new business crediting window. Defined by the date where the organization's first payment or deposit happened."
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREDITING_WINDOW_START" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: crediting_window_end {
    description: "End of the new business crediting window. Defined by RevOps Rules of Engagement based on owner team and segment."
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREDITING_WINDOW_END" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_payment {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."LAST_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_revenue {
    description: "Date that the first revenue is recorded for the contract."
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_REVENUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_prepaid_invoice_payment {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_PREPAID_INVOICE_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_eor_invoice_due {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.first_eor_invoice_due_date AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_prepaid_invoice_payment {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."LAST_PREPAID_INVOICE_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_saas_revenue {
    type: time
    timeframes: [
      date,
      month
    ]
    sql: CAST(${TABLE}."LAST_SAAS_REVENUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: max_churn_month {
    description: "Month that most recent churn event was recorded. This does not include the current incomplete month."
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_churn_month AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_order_form_signed {
    description: "Earliest date that an order form was signed"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.first_order_form_signed_date AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_order_form_start {
    description: "First start date across all order forms in the org"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.first_order_form_start_date AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_order_form_end {
    description: "Last end date across all order forms in the org"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.last_order_form_end_date AS TIMESTAMP_NTZ) ;;
  }

#}

##################
#----Timestamps----#
##################
#{

  dimension_group: msa_client_first_signature {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."MSA_CLIENT_FIRST_SIGNATURE_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_hr_access_status_changed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DEEL_HR_ACCESS_STATUS_CHANGED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ea_redlining_enabled {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EA_REDLINING_ENABLED_DATE" ;;
  }

  dimension_group: max_discount_ic_end {
    description: "The latest discount end date per organization if the organization has an IC pricing discount applied to one of its contracts"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_discount_ic_end AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_hr_last_enabled {
    description: "Timestamp for when Deel HR was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_hr_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: global_payroll_last_enabled {
    description: "Timestamp for when Global Payroll was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.global_payroll_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_engage_learning_last_enabled {
    description: "Timestamp for when Deel Engage Learning was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_engage_learning_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_engage_career_last_enabled {
    description: "Timestamp for when Deel Engage Career was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_engage_career_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_engage_performance_last_enabled {
    description: "Timestamp for when Deel Engage Performance was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_engage_performance_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_engage_survey_last_enabled {
    description: "Timestamp for when Deel Engage Survey was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_engage_survey_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }


  dimension_group: deel_engage_last_enabled {
    description: "Timestamp for when Deel Engage was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_engage_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_peo_last_enabled {
    description: "Timestamp for when Deel PEO was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_peo_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_shield_last_enabled {
    description: "Timestamp for when Deel Shield was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_shield_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_not_deleted_integration_installed_at {
    description: "Timestamp for the earliest integration installation for integrations that are not deleted for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.min_not_deleted_integration_installed_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_not_deleted_integration_activated_at {
    description: "Timestamp for the earliest integration activation for integrations that are not deleted for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.min_not_deleted_integration_activated_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: most_recent_integration_deleted_at {
    description: "Timestamp for the most recent integration deletion for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_integration_deleted_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: most_recent_deleted_integration_activated_at {
    description: "Timestamp for the most recent integration activation for itnegrations that are deleted for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_deleted_integration_activated_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: org_equity_enabled_at {
    description: "Timestamp when the org became equity enabled. This is only required for eor employees"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.org_equity_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: insights_enabled_at {
    description: "Timestamp when the org became insights enabled. This is only available after 2024 Feb"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.insights_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: default_insights_enabled_at {
    description: "Estimated Timestamp when the org became equity enabled. For orgs that enabled insights before 2024 Feb, we are estimating this time with first chat timestamp, org creation timestamp, etc."
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.default_insights_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: usp_enabled_at {
    description: "Timestamp for when the USP (embedded payroll) was first activated at entity level in the organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.usp_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: auto_billing_first_enabled {
    description: "Timestamp when auto-billing was first enabled for the organization."
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.auto_billing_first_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: auto_billing_last_enabled {
    description: "Timestamp when auto-billing was most recently enabled for the organization."
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.auto_billing_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: autopay_first_enabled {
    description: "Timestamp when autopay was first enabled for the organization."
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.autopay_first_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: autopay_last_enabled {
    description: "Timestamp when autopay was most recently enabled for the organization."
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.autopay_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ewa_activated {
    description: "Timestamp when Earned Wage Access (currently named Anytime Pay) was first activated for the organization."
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.ewa_activated_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: netx_terms_created {
    description: "Timestamp when NetX terms were created."
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.netx_terms_created_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_credit_score_created {
    description: "Creation timestamp of the first credit score for one of the entities of organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_credit_score_created_at ;;
  }

  dimension_group: onboarding_completed {
    description: "Timestamp of when the onboarding process was completed"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.onboarding_completed_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: mandatory_overdue_fee_setting_created {
    description: "Timesteamp when the mandatory payment of overdue fee invoices was last enforced for the organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.mandatory_overdue_fee_setting_created_at ;;
  }
#}

  dimension_group: ats_enabled_at {
    description: "Timestamp when the ATS was enabled for the organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ats_enabled_at ;;
  }

  dimension_group: workforce_planning_last_enabled_at {
    description: "Timestamp when workforce planning was last enabled. Only for Orgs with WFP active"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.workforce_planning_last_enabled_at ;;
  }
#}

##################
#----CUSTOM dimension----#
##################
#{

  dimension: admin_org_link {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID"  ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
    label: "View Org in Admin"
  }

  dimension: ic_contracts_active  {
    type: number
    group_label: "1) Organization Dimensions"
    sql: ${milestone_contracts_active} + ${fixed_contracts_active} + ${payg_contracts_active} ;;
    description: "Count of IC contracts active per organization"
  }


  dimension: is_smb_saas_revenue_latest_6months_less_than_50 {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${saas_revenue_latest_6months} <50 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $50 total saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_100 {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${saas_revenue_latest_6months} <100 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $150 total saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_150 {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${saas_revenue_latest_6months} <150 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $150 total saas revenue in past 6months"
  }

  dimension: is_new_organization {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${age_in_months} <= 3 or ${age_in_months} is null;;
    description: "CS Ops definition of new organizaton. If the first payment ever happened less than 3 months ago or if there was no first payment."
  }

  dimension: is_custom_documents_active {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${deel_hr_enabled} and ${number_custom_documents} > 1;;
    description: "Onboarding Definition of Active Organization for Custom Documents"
  }

  dimension: daily_digest_100_orgs_release{
    type: yesno
    sql: iff(${organization_id} in (64353,31253,43244,37001,104362,57569,60082,49937,79263,41829,3597,4083,42098,44890,37512,34390,43499,60267,34144,55329,26800,4901,70813,5441,29222,81476,13008,36251,105694,44743,46644,71184,43493,60489,48380,45134,62212,84626,56397,8267,64170,3643,4651,3965,81772,37361,104274,64576,30814,70162,42323,77927,5329,57880,7162,70577,82231,66440,40143,3568,39382,109224,83065,75870,53778,28338,51818,30229,34576,47644,77330,37035,37790,32999,73269,52679,40187,84688,55467,5419,6948,69531,38384,42868,3906,27388,76021,63196,32247,60747,15445,36473,55657,68629,37961,25938,49247,4948,29394,82864)
            ,'true','false');;
    description: "A custom dimension made specifically for the Daily Digest product release in the Notifications team.
    Person to contact - Javi Diez or Penko Atanaschev
    It will be deleted after the feature has been released to a 100%"
  }

  dimension: daily_digest_1100_orgs_release{
    type: yesno
    sql: iff(${organization_id} in (69111,38080,3679,33940,27190,3537,6548,6481,41385,51094,35335,26272,40146,84677,13885,64252,51924,70467,6725,52338,43086,70927,42773,84444,106957,108117,52529,57725,12425,42578,66557,6798,31923,110057,112761,38389,62640,14635,48654,66460,73043,54501,4431,62574,64227,60999,40690,10399,33958,4153,45452,69631,69060,104496,78192,63567,47018,73163,84353,50494,33114,45311,12612,52912,5431,70644,42833,36927,48604,26200,47359,86944,14673,107781,66335,57070,29328,109695,82627,36828,69260,66666,32087,44793,45503,104297,34518,115917,43240,65742,32645,50768,75544,60506,36799,52144,66946,26664,62335,36972,82906,107278,85646,5812,34919,68426,35315,76192,56393,34188,108331,116396,3911,50262,26551,44259,41193,70282,32786,86785,40797,70601,47791,28470,13773,69521,34384,27447,28043,12218,107617,46083,32437,37600,7934,70942,66675,75974,49710,48781,35958,48375,36187,5677,53979,9513,64071,24751,84230,49505,64944,37782,12667,52741,39286,30129,6120,57885,33601,105654,37176,5597,51123,69123,71815,8002,114539,52184,46270,73362,74437,26484,56882,51171,31331,9999,52633,51107,75459,36107,77067,49563,62396,81177,6189,36262,114124,60791,108431,70144,44062,30317,54472,110307,33245,76921,64690,57463,81323,80310,107913,73013,33524,12938,41236,37563,33366,69649,50693,6724,34065,33898,34273,30486,32170,51787,69489,36885,113849,56677,12140,51121,66098,3651,49736,46298,33630,50923,5499,43835,52963,36459,82894,37325,24587,71914,81739,43076,39285,26496,4112,38152,52406,42778,31941,40155,103291,46935,31100,5884,8185,61801,115712,37381,112808,60290,76927,54829,61870,51230,39661,24815,54498,52408,10622,8434,44656,5583,51325,73727,4925,28972,12475,81462,67039,70131,78187,66893,6410,8227,6197,79978,33365,51446,40729,51258,50889,45979,64282,61836,56977,25084,70055,84863,31436,73486,112213,44704,51424,25094,48023,71748,40624,45369,34088,50467,74313,67175,108154,37578,65303,66370,39497,7253,13452,43594,103667,31422,111836,111440,69890,60844,62509,30930,81320,70166,111685,51233,86245,66641,111657,52415,67521,48986,14206,68954,30614,32966,6941,85787,50816,109318,45947,70798,41796,81176,116394,38169,52803,10700,107818,43269,57865,39419,78222,47462,4180,50959,6677,3645,47696,33432,46475,108913,67021,35730,61054,60087,69187,81721,35504,33513,60729,78216,61061,42170,7711,75405,14450,50759,51317,37949,56751,34013,39926,3693,42568,103029,86727,105223,38370,41891,53021,37134,29527,74940,62459,8495,41730,4179,12844,69683,68870,69180,7369,49072,59454,70854,67973,9894,39655,29116,36684,44002,50879,28221,56449,9237,56656,84599,40027,52093,8609,27328,56910,8995,10796,32819,44821,66594,51869,39825,42173,45960,9866,43671,6856,26242,32803,54195,70890,60525,33667,13180,14459,24067,49587,52444,82896,69654,52621,83593,48468,72765,58645,6506,6205,69152,69823,83178,60965,9544,4941,34552,11072,31283,12179,79991,52360,40106,40262,51891,43893,49463,6685,12301,47541,26545,52314,58259,60065,33258,61229,44398,64915,63965,30139,32671,52394,4003,27469,33827,32376,24326,63494,58245,103761,30296,39175,6165,68422,43558,33193,57303,63586,73708,36474,36810,52765,51567,46458,41612,52413,51596,34555,60639,69527,50566,38003,40999,44877,110695,67086,6334,42689,65705,4969,51835,33086,69507,52672,25141,68694,42446,55356,53060,13806,35627,47944,35927,53663,5219,39351,49128,73062,34245,64789,5043,14419,40221,7848,115489,5832,24708,51392,6010,64041,60972,33058,8817,36562,40595,107584,82834,52337,75117,64199,44104,111061,27961,27955,68747,7065,70028,34348,68561,44068,52987,110500,56030,41145,48936,108777,82695,45897,33890,51992,31521,26347,36016,24516,57250,114133,45974,37890,51667,53079,47995,42052,32724,11250,54370,74714,52182,115930,9939,36568,58193,60090,37391,40024,37939,40047,52839,3801,7359,75806,67821,68248,65382,41366,51218,26826,54943,32476,48159,52066,9510,67330,77246,77265,55375,63957,79809,38660,67221,61404,41295,105005,69344,112018,45718,13778,43673,61601,112402,116729,76197,82108,64178,47189,66676,5896,47745,7964,42838,47268,81786,44783,52151,113358,45827,69213,65212,3774,68267,50135,82276,57347,79918,106275,107968,53377,74099,33403,4781,66077,82236,105781,34527,11654,43590,12386,34457,52005,69273,78099,45385,38104,7291,45296,52834,62646,81189,6470,42887,63165,5229,48926,67787,5708,38203,81725,10516,77155,68522,50082,64496,41001,3810,81426,69419,45508,49494,7026,67596,64026,46013,57480,8481,67092,107554,50931,44962,71743,37041,31169,6427,47143,41172,43080,28596,57852,39127,70371,6158,44953,75212,83296,40088,71669,42154,76932,48836,82237,56017,51440,24514,12613,56622,50821,61622,56194,6423,63990,35298,104600,36297,10842,68316,33172,67763,49274,38385,34189,108143,37583,33437,32196,36818,53177,10402,6686,57210,51478,25933,56329,61625,75022,36843,46152,42661,38428,62550,5005,29521,30702,17920,50092,104490,116905,5270,57479,38496,107195,62993,13267,4550,63375,109705,34782,52080,62125,62026,63516,5500,41399,108123,5561,111055,47428,48702,41320,77110,105336,4728,36651,52258,104356,74764,89340,55289,28339,53596,39429,4755,53068,46234,70827,29898,69600,4933,52702,107144,41317,68573,32960,5325,50158,59016,112784,61274,42365,63623,6535,74755,42473,73595,38823,43723,11199,31977,81467,14474,50200,112204,52575,13708,50165,6384,8540,61004,52118,44136,52026,114170,60830,51132,39088,9825,51769,8030,64174,30624,69713,37572,72875,40331,38391,77141,62256,61951,41768,64729,30036,28652,39532,38696,40948,49467,61900,14164,58058,62514,42813,66823,48403,81920,70720,6403,6072,50956,5980,42243,4767,41272,64727,47723,12930,25174,4358,51294,37111,66465,12527,69162,41417,6152,52262,83843,53496,32871,5738,80297,36085,33386,45073,43680,103250,10636,5227,67144,52760,84551,38233,56344,45523,107115,51499,33357,62688,41091,82826,48544,44735,46407,104157,26226,8983,4091,5428,45911,81037,57172,66197,28534,83128,51819,48215,105347,51455,57821,48982,34296,10151,67242,55450,45697,80451,56418,45387,63293,84278,13968,46403,39820,53179,53012,67223,42433,40239,58070,108735,52033,49464,109140,78070,45483,51104,41066,40810,36721,70121,16470,69122,4165,48485,66667,61413,105396,41774,67172,11168,67767,61383,107297,64353,31253,43244,37001,104362,57569,60082,49937,79263,41829,3597,4083,42098,44890,37512,34390,43499,60267,34144,55329,26800,4901,70813,5441,29222,81476,13008,36251,105694,44743,46644,71184,43493,60489,48380,45134,62212,84626,56397,8267,64170,3643,4651,3965,81772,37361,104274,64576,30814,70162,42323,77927,5329,57880,7162,70577,82231,66440,40143,3568,39382,109224,83065,75870,53778,28338,51818,30229,34576,47644,77330,37035,37790,32999,73269,52679,40187,84688,55467,5419,6948,69531,38384,42868,3906,27388,76021,63196,32247,60747,15445,36473,55657,68629,37961,25938,49247,4948,29394,82864,3536,34305)
            ,'true','false');;
    description: "A custom dimension made specifically for the Daily Digest product release in the Notifications team.
    Person to contact - Javi Diez or Penko Atanaschev
    It will be deleted after the feature has been released to a 100%"
  }

  dimension: daily_digest_release{
    type: yesno
    sql: ${TABLE}."IS_DAILY_DIGEST_ACTIVE";;
    description: "A custom dimension made specifically for the Daily Digest product release in the Notifications team.
    Person to contact - Javi Diez or Penko Atanaschev
    It will be deleted after the feature has been released to a 100%"
  }

  dimension: new_organization_or_invoice_paid {
    type: string
    sql: case when datediff('day', ${created_at_date}, current_date()) < 20 then 'New Organization'
      when datediff('day', ${last_payment_date}, current_date()) < 90 then 'Invoice Paid Last 90 days'
      else 'Inactive' end ;;
    description: "Custom dimension for Alviere Wallet rollout to allow to only show orgs that have paid an invoice or that are new"
  }

  dimension: has_credit_score_before_completed_onboarding{
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${first_credit_score_created_date} < ${onboarding_completed_date};;
    description: "True if org has credit score populated before completed onboarding"
  }

  dimension: pctg_cdd_entities {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${count_cdd_entities} / ${count_entities} ;;
    description: "Pctg of org entities that have gone through CDD"
  }

  dimension: pctg_cdd_approved_entities {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${count_cdd_approved_entities} / ${count_cdd_entities} ;;
    description: "Pctg of org entities that have approved CDD over org entities that have gone through CDD"
  }

#}

#}






####################################
####################################
#----Measures----#
####################################
####################################
#{

##################
#----General----#
##################
#{

  measure: counts_orgs_payable_last_month {
    group_label: "L1 Organization Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [was_organization_payable_last_month: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: sum_expected_contractors {
    type: sum
    group_label: "Contract Measures"
    sql: ${expected_contractors} ;;
  }

  measure: sum_expected_shield {
    type: sum
    group_label: "Contract Measures"
    sql: ${expected_shield} ;;
  }

  measure: sum_expected_ftes {
    type: sum
    group_label: "Contract Measures"
    sql: ${expected_ftes} ;;
  }

  measure: count {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [id, legal_company_name, company_name, csm]
  }

  measure: count_ea_review_allowed {
    group_label: "EA Redlining Measures"
    type: count_distinct
    filters: [is_ea_review_allowed: "true"]
    drill_fields: [id, legal_company_name, company_name, csm]
    description: "Number of organisations where reviewing the EA before sending to the employee is allowed"
  }

  measure: count_ea_redlining_allowed {
    group_label: "EA Redlining Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: {
      field: is_ea_redlining_allowed
      value: "yes"
    }
    drill_fields: [id, legal_company_name, company_name, csm, is_ea_redlining_allowed]
  }

#}

####################################
#----Product Activation Counts----#
####################################

#{

  measure: count_orgs_with_api_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [has_api_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_insights_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [has_insights_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_eor_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_eor_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_ic_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_ic_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_premium_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_premium_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_hr_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_hr_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_global_payroll_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_global_payroll_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_engage_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_engage_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_peo_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_peo_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_shield_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_shield_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: counts_orgs_with_equity_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [has_equity: "yes"]
    drill_fields: [standard_organization_drill*]
  }

#}

##################
#----Contracts----#
##################
#{

  measure: sum_total_contracts_ever {
    group_label: "Contract Measures"
    type: sum
    sql: ${total_contracts_ever} ;;
  }

  measure: sum_total_eor_contracts_ever {
    group_label: "Contract Measures"
    type: sum
    sql: ${total_eor_contracts_ever} ;;
  }

  measure: sum_total_bgc_contracts_ever {
    group_label: "Contract Measures"
    type: sum
    sql: ${total_bgc_contracts_ever} ;;
  }

  measure: average_pctg_contracts_with_bgc {
    group_label: "Contract Measures"
    type: average
    value_format_name: percent_1
    sql: ${pctg_contracts_with_bgc} ;;
  }

  measure: count_eor_contracts_active {
    description: "Sum of active contracts, only for EOR contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${eor_contracts_active} ;;
  }

  measure: count_eor_contracts_active_with_mobility {
    description: "Sum of active contracts, only for EOR contracts with Mobility Service"
    type: sum
    group_label: "Contract Measures"
    sql: ${eor_contracts_active_with_mobility} ;;
  }

  measure: count_peo_contracts_active {
    description: "Sum of active contracts, only for PEO contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${peo_contracts_active} ;;
  }

  measure: count_milestone_contracts_active {
    description: "Sum of active contracts, only for milestone contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${milestone_contracts_active} ;;
  }

  measure: count_total_contracts_active {
    description: "Sum of active contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${total_contracts_active} ;;
  }

  measure: count_fixed_contracts_active {
    description: "Sum of active contracts, only for ongoing_time_based contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${fixed_contracts_active} ;;
  }

  measure: count_payg_contracts_active {
    description: "Sum of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${payg_contracts_active} ;;
  }

  measure: count_ic_contracts_active {
    description: "Sum of active contracts, for IC types"
    type: sum
    group_label: "Contract Measures"
    sql: ${ic_contracts_active} ;;
  }

  measure: count_shielded_contracts_active {
    description: "Sum of active contracts, only for shielded contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${shielded_contracts_active} ;;
  }

  measure: count_contracts_active_w_visa {
    type: sum
    group_label: "Contract Measures"
    sql: ${contracts_active_w_visa} ;;
  }

  measure: count_equities {
    type: sum
    group_label: "Equity Measures"
    sql: ${number_of_equities} ;;
  }

  measure: count_profiles_with_equities {
    type: sum
    group_label: "Equity Measures"
    sql: ${number_of_profiles_with_equity} ;;
  }

  measure: count_gp_contracts_active {
    description: "Sum of active contracts, only for GP contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${gp_contracts_active} ;;
  }

  measure: count_hris_contracts_active {
    description: "Sum of active contracts, only for HRIS contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${hris_contracts_active} ;;
  }

  measure: count_premium_contracts_active {
    description: "Sum of active contracts, only for premium contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${premium_contracts_active} ;;
  }

  measure: count_hris_not_lw_contracts_active {
    description: "Sum of active contracts, only for HRIS workers excluding those with lightweight UI"
    type: sum
    group_label: "Contract Measures"
    sql: ${hris_not_lw_contracts_active} ;;
  }
#}

##################
#----MRR----#
##################
#{

  measure: sum_initial_mrr {
    description: "Sum of initial MRR agreed for the account when they became a customer of Deel - sources from salesforce"
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${account_initial_mrr} ;;
  }

  measure: sum_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month"
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${mrr} ;;
  }

  measure: sum_eor_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${eor_mrr} ;;
  }
  measure: sum_milestone_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for Milestone IC contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${milestone_mrr} ;;
  }

  measure: sum_payg_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for PAYG IC contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${payg_mrr} ;;
  }

  measure: sum_fixed_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for Fixed IC contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${fixed_mrr} ;;
  }
  measure: sum_shield_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${shield_mrr} ;;
  }

  measure: sum_other_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts."
    group_label: "MRR Measures"
    type: sum
    value_format_name: usd
    sql:  ${other_mrr} ;;
  }

  measure: sum_last_month_revenue_gp {
    description: "Sum of revenue mapped recorded in the last completed month. Only for Glocal Payroll revenue category."
    group_label: "MRR Measures"
    type: sum
    value_format_name: usd
    sql:  ${last_month_revenue_gp} ;;
  }

  measure: sum_last_month_revenue_peo {
    description: "Sum of revenue mapped recorded in the last completed month. Only for PEO revenue category"
    group_label: "MRR Measures"
    type: sum
    value_format_name: usd
    sql:  ${last_month_revenue_peo} ;;
  }

#}

##################
#----Product Interest----#
##################
#{
  measure: organizations_with_product_interest {
    description: "Distinct number of organizations that showed interest during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_product_interest: "true"]
  }

  measure: organizations_with_eor_interest {
    description: "Distinct number of organizations that showed interest in EOR during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_eor_interest: "true"]
  }

  measure: organizations_with_ic_interest {
    description: "Distinct number of organizations that showed interest in IC during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_ic_interest: "true"]
  }

  measure: organizations_with_gp_interest {
    description: "Distinct number of organizations that showed interest in GP during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_gp_interest: "true"]
  }

  measure: organizations_with_deel_hr_interest {
    description: "Distinct number of organizations that showed interest in Deel HR during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_deel_hr_interest: "true"]
  }

  measure: organizations_with_engage_interest {
    description: "Distinct number of organizations that showed interest in engage during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_engage_interest: "true"]
  }

  measure: organizations_with_peo_interest {
    description: "Distinct number of organizations that showed interest in PEO during the product of interest signup step"
    type: count_distinct
    group_label: "Product Interest Measures"
    sql: ${organization_id} ;;
    filters: [has_peo_interest: "true"]
  }

  measure: pctg_organizations_with_product_interest {
    description: "Pctg number of organizations that showed interest in a product during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_product_interest} , ${count}) ;;
    value_format_name: percent_1
  }

  measure: pctg_organizations_with_eor_interest {
    description: "Pctg number of organizations that showed interest in eor during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_eor_interest}, ${organizations_with_product_interest});;
    value_format_name: percent_1
  }

  measure: pctg_organizations_with_ic_interest {
    description: "Pctg number of organizations that showed interest in ic during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_ic_interest}, ${organizations_with_product_interest});;
    value_format_name: percent_1
  }

  measure: pctg_organizations_with_gp_interest {
    description: "Pctg number of organizations that showed interest in gp during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_gp_interest}, ${organizations_with_product_interest});;
    value_format_name: percent_1
  }

  measure: pctg_organizations_with_deel_hr_interest {
    description: "Pctg number of organizations that showed interest in deel hr during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_deel_hr_interest}, ${organizations_with_product_interest});;
    value_format_name: percent_1
  }

  measure: pctg_organizations_with_engage_interest {
    description: "Pctg number of organizations that showed interest in engage during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_engage_interest}, ${organizations_with_product_interest});;
    value_format_name: percent_1
  }

  measure: pctg_organizations_with_peo_interest {
    description: "Pctg number of organizations that showed interest in PEO during the product of interest signup step"
    type: number
    group_label: "Product Interest Measures"
    sql: div0(${organizations_with_peo_interest}, ${organizations_with_product_interest});;
    value_format_name: percent_1
  }

  measure: total_workforce {
    type: sum
    hidden: yes
    group_label: "Workforce Size"
    label: "# Total Workforce"
    sql: ${TABLE}.total_workforce ;;
  }

  measure: total_workforce_nam {
    type: sum
    group_label: "Workforce Size"
    label: "# Total Workforce - NAM"
    sql: ${TABLE}.total_workforce_nam ;;
  }

  measure: total_workforce_emea {
    type: sum
    group_label: "Workforce Size"
    label: "# Total Workforce - EMEA"
    sql: ${TABLE}.total_workforce_emea ;;
  }

  measure: total_workforce_latam {
    type: sum
    group_label: "Workforce Size"
    label: "# Total Workforce - LATAM"
    sql: ${TABLE}.total_workforce_latam ;;
  }

  measure: total_workforce_apac {
    type: sum
    group_label: "Workforce Size"
    label: "# Total Workforce - APAC"
    sql: ${TABLE}.total_workforce_apac ;;
  }

  measure: avg_pctg_cdd_entities {
    type: average
    group_label: "Entity Metrics"
    label: "Avg Pctg CDD Entities"
    sql: ${pctg_cdd_entities} ;;
    value_format_name: percent_0
    description: "Avg number of entities that have gone through the CDD process"
  }

  measure: avg_pctg_cdd_approved_entities {
    type: average
    group_label: "Entity Metrics"
    label: "Avg Pctg Approved CDD Entities"
    sql: ${pctg_cdd_approved_entities} ;;
    value_format_name: percent_0
    description: "Avg number of entities that have passed the CDD process over entities that have gone through the CDD Process"
  }


#}

  ##################
  #----Payroll and Payment Milestones----#
  #{

  measure: count_gp_entities_milestone_due_today {
    group_label: "Payroll Cycle Milestones"
    description: "Number of GP entities with a payroll or payment milestones due today"
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_gp_entities_milestone_due_today ;;
  }

  measure: count_gp_entities_milestone_overdue {
    group_label: "Payroll Cycle Milestones"
    description: "Number of GP entities with a payroll or payment milestones overdue"
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_gp_entities_milestone_overdue ;;
  }

  #}


}

view: org_with_clv {
  derived_table: {
    sql:
      select
        org.organization_id,
        avg_usd_12
      from analytics.core.dim_organization org
      left join analytics.revenue.dim_customer_lifetime_value clv
        on org.company_size_segment = clv.company_size_segment

      ;;
  }
  dimension: organization_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.organization_id ;;
    hidden: yes
  }
  dimension: avg_usd_12 {
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}.avg_usd_12 ;;
    hidden: yes
  }
  measure: roi_1_year {
    type: sum
    value_format: "$###,###.00"
    sql: ${avg_usd_12} ;;
  }
}
