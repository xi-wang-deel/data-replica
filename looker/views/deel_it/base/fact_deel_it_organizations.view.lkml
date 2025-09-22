view: fact_deel_it_organizations {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_organizations
   -- if prod -- analytics.deel_it.fact_deel_it_organizations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_PARK' ;;
## Created date:12/20/24;;
## Updated date:12/20/24;;
## Description:'Information about Organizations on the Deel IT Platform';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cognism_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.cognism_id ;;
    description: "Hofy use a third party SaaS plugin for salesforce called Cognism that enriches our customer organization data with useful metadata (headcount, industry and more). They do an entity matching on the organization and provide a unique identifier for each corporate entity. We include is here as a know good third party matching key."
  }

  dimension: deel_organization_uuid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_organization_uuid ;;
    description: "Deel Organization UUID pulled from the Deel IT platform. The field will populate if the customer already is a Deel IT customer and is synced. Syncing is managed by Deel IT Backend. Please use this with is_deel_it_ready flag when retrieving Deel IT customers as it can be the case that the customer has a Deel IT UUID but is not ready to be synced."
  }

  dimension: is_deel_it_ready {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.is_deel_it_ready;;
    description: "Deel IT ready flag status for organization migration to Deel IT."
  }

  dimension: deel_last_updated_at{
    type: date_time
    group_label: "Organization"
    sql: ${TABLE}.deel_last_updated_at;;
    description: "Deel IT last updated at timestamp."
  }

  dimension: default_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.default_subsidiary_id ;;
    description: "Foreign key to subsidiaries that gives which of this organizations should be considered the default. Typically this denotes the HQ country of the organization."
  }

  dimension: hofy_organization_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_organization_id ;;
    description: "Hofy's internal platform identifier for a customer organization. These are incrementing integers. We have an organization entry for every organization that has ever had an account, including those who do trials and then churn. One organization can have multiple subsidiaries which we refer to in our data model as billing entities."
    link: {
      label: "View on Hofy Admin"
      url: "https://admin.app.hofy.com/organizations/{{ value }}/details"
    }
  }

  dimension: hofy_organization_int_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.hofy_organization_int_id ;;
    description: "Hofy no longer produces integer IDs for organizations. As Deel requires these for integration into the organizations model we generate one that is unique and repeatable."
  }

  dimension: hofy_salesforce_account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_salesforce_account_id ;;
    description: "The salesforce account ID for this organization. When a deal is closed with a new customer the accounts team will create their account in the Hofy platform, then copy paste the Hofy organization id back into salesforce. Not all salesforce accounts get an entry in this table as organizations that do not convert never get a hofy platform organization id."
  }

  dimension: id_deprecated {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.id_deprecated ;;
    description: "Deprecated integer ID for hofy organizations. Used in wider deel models where an integer id is required"
  }

  dimension: id_to_md5_to_hex {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.id_to_md5_to_hex ;;
    description: "Hash of the organization ID used to generate integer ids for orgs that were created after we stopped issuing them"
  }

  dimension: partner_organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_organization_id ;;
    description: "Foreign key on self table where a customer organization was brought to us by a partner"
  }

  dimension: referral_partner_account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.referral_partner_account_id ;;
    description: "Where an organization was acquired through a referral, which organization refered them"
  }

  dimension: account_executive_owner {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.account_executive_owner ;;
    description: "Legacy hofy salesforce account owner for this organization"
  }

  dimension: account_website_domain {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.account_website_domain ;;
    description: "Top level domain address of the customers website"
  }

  dimension: byod_activation_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.byod_activation_fee_currency ;;
    description: "Currency for byod_activation_fee_amount"
  }

  dimension: byod_storage_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.byod_storage_fee_currency ;;
    description: "Currency for byod_storage_fee_amount"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.company_size_segment ;;
    description: "Hofys internal banding for customer size segments, included here so we can reconcile reports back to Hofys existing BI reports."
  }

  dimension: company_size_segment_simple {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.company_size_segment_simple ;;
    description: "Simplified version of company size segment into small, medium and large"
  }

  dimension: credit_limit_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.credit_limit_currency ;;
    description: "Currency for credit_limit_amount"
  }

  dimension: currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.currency ;;
    description: "Default currency for this organization"
  }

  dimension: customer_acquisition_channel_l1 {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.customer_acquisition_channel_l1 ;;
    description: "Legacy acquisition channel from Hofys salesforce"
  }

  dimension: customer_starting_terms_type {
    type: string
    group_label: "Terms"
    sql: ${TABLE}.customer_starting_terms_type ;;
    description: "Terms and conditions under which this customer originally signed"
  }

  dimension: customer_success_owner {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.customer_success_owner ;;
    description: "Legacy Hofy salesforce customer success owner"
  }

  dimension: deel_customer_type {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.deel_customer_type ;;
    description: "Whether this customer is Deel, was referred by deel or came through the Deel API"
  }

  dimension: default_contract_end_option_accessories {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.default_contract_end_option_accessories ;;
    description: "What should be the default action at the end of a rental contract for accessories"
  }

  dimension: default_contract_end_option_devices {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.default_contract_end_option_devices ;;
    description: "What should be the default action at the end of a rental contract for devices (laptops tablets and phones)"
  }

  dimension: default_contract_extend_option_accessories {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.default_contract_extend_option_accessories ;;
    description: "What should be the default action when a customer extends a rental contract for accessories"
  }

  dimension: default_contract_extend_option_devices {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.default_contract_extend_option_devices ;;
    description: "What should be the default action when a customer extends a rental contract for devices (laptops tablets and phones)"
  }

  dimension: default_payment_type {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.default_payment_type ;;
    description: "Customers default payment type configuration"
  }

  dimension: default_subsidiary_country {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.default_subsidiary_country ;;
    description: "Country in which this organizations default subsidiary is based"
  }

  dimension: default_subsidiary_country_code {
    type: string
    group_label: "Location"
    sql: ${TABLE}.default_subsidiary_country_code ;;
    description: "Geographical region for where the customer is located. We take the two digit ISO country code for where the main subsidiary of the organization is located, as entered into salesforce by the account execs."
  }

  dimension: default_subsidiary_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.default_subsidiary_name ;;
    description: "Name of this organizations default subsidiary"
  }

  dimension: default_subsidiary_registered_company_number {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.default_subsidiary_registered_company_number ;;
    description: "A catch all field to store the local region government identifer for each organization. In the UK this would be the Companys House registration number for example, but we store IDs from different registration regimes all in the same field."
  }

  dimension: default_subsidiary_address {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.default_subsidiary_address ;;
    description: "Address of this organizations default subsidiary"
  }

  dimension: default_subsidiary_post_code {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.default_subsidiary_post_code ;;
    description: "Post code of this organizations default subsidiary"
  }

  dimension: device_acquisition_type {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.device_acquisition_type ;;
    description: "Whether this org defaults to purchase or rental"
  }

  dimension: device_rental_payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.device_rental_payment_schema ;;
    description: "Default payment schema (upfront, monthly, annual) for new contracts"
  }

  dimension: device_service_bundle_name {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.device_service_bundle_name ;;
    description: "Which bundle type to use by default for all new contracts"
  }

  dimension: device_service_payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.device_service_payment_schema ;;
    description: "Default payment schema for all new service packages"
  }

  dimension: device_warranty_payment_schema {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.device_warranty_payment_schema ;;
    description: "Default payment schema for all new warranties"
  }

  dimension: domain {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.domain ;;
    description: "The web domain for the customer organization with the pre-pending `www.` removed. We capture this in salesforce at account creation and where missing patch it with the email domain of the customers users (managment level)."
  }

  dimension: first_terms_and_conditions_name {
    type: string
    group_label: "Terms"
    sql: ${TABLE}.first_terms_and_conditions_name ;;
    description: "New of the terms and conditions under which the organization signed"
  }

  dimension: hofy_account_owner {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.hofy_account_owner ;;
    description: "Legacy Hofy salesforce account owner"
  }

  dimension: hofy_opportunity_owner {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.hofy_opportunity_owner ;;
    description: "Legacy Hofy salesforce opportunity owner"
  }

  dimension: hofy_sales_territory {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.hofy_sales_territory ;;
    description: "Legacy Hofy salesforce sales territory"
  }

  dimension: hris_platform {
    type: string
    group_label: "Integrations"
    sql: ${TABLE}.hris_platform ;;
    description: "Which HRIS platform this org has integrated by name"
  }

  dimension: industry_l1 {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.industry_l1 ;;
    description: "Legacy hofy salesforce industry name"
  }

  dimension: industry_l1_source {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.industry_l1_source ;;
    description: "Legacy hofy salesforce source name for the industry field eg linkedin"
  }

  dimension: laptop_config_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.laptop_config_fee_currency ;;
    description: "Currency for laptop_config_fee_amount"
  }

  dimension: latest_terms_and_conditions_name {
    type: string
    group_label: "Terms"
    sql: ${TABLE}.latest_terms_and_conditions_name ;;
    description: "The name of the orgs current terms and conditions"
  }

  dimension: mdm_fee_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.mdm_fee_currency ;;
    description: "Currency for the mdm_fee_amount"
  }

  dimension: onboarding_specialist_owner {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.onboarding_specialist_owner ;;
    description: "Legacy Hofy salesforce onboarding specialist"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Display name of the overarching customer organization."
  }

  dimension: organization_type {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_type ;;
    description: "Organization category - can be customer or partner"
  }

  dimension: partner_organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.partner_organization_name ;;
    description: "If the customer was brought to us by a partner, what was that partners name"
  }

  dimension: platform_tier {
    type: string
    group_label: "SaaS"
    sql: ${TABLE}.platform_tier ;;
    description: "The SaaS subscription level (Lite, Premium etc)"
  }

  dimension: referral_partner_organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.referral_partner_organization_name ;;
    description: "If the customer was brought to us by a referral, what was that referrers name"
  }

  dimension: salesforce_account_classification {
    type: string
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.salesforce_account_classification ;;
    description: "Legacy hofy salesforce field for whether the account is dormant or never activated"
  }

  dimension: status {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.status ;;
    description: "Current status of the organization such as active"
  }

  dimension: user_email_domain {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.user_email_domain ;;
    description: "Most commonly used email domail for users of this organization"
  }

  dimension: byod_activation_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.byod_activation_fee_amount ;;
    description: "Activation fee charged for managing a customer purchased device on the Deel IT platform"
  }

  dimension: byod_storage_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.byod_storage_fee_amount ;;
    description: "Storage fee charged for managing a customer purchased device on the Deel IT platform"
  }

  dimension: company_headcount_salesforce {
    type: number
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.company_headcount_salesforce ;;
    description: "The total employee headcount for this customer organization, populated by Cognism in the first instance but patched by our account execs under their discretion. We use this to categorise our customers in `company_size_segment`, and include here so we can remap to Deel customer size segments."
  }

  dimension: count_all_contracts {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.count_all_contracts ;;
    description: "Count of all contracts this customers has placed with Deel IT"
  }

  dimension: count_all_users {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_all_users ;;
    description: "Count of all Deel IT users for this organization"
  }

  dimension: count_contract_countries {
    type: number
    group_label: "Location"
    sql: ${TABLE}.count_contract_countries ;;
    description: "Count of unique countries where this organization has contracts by user location"
  }

  dimension: count_contract_regions {
    type: number
    group_label: "Location"
    sql: ${TABLE}.count_contract_regions ;;
    description: "Count of all unique regions where this organization has contracts by user location"
  }

  dimension: count_devices_over_platform_tier_limit {
    type: number
    group_label: "SaaS"
    sql: ${TABLE}.count_devices_over_platform_tier_limit ;;
    description: "Count of devices on platform for the organizatoin over their license tier limit"
  }

  dimension: count_dse_completed_users {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_dse_completed_users ;;
    description: "Number of users in this org who have completed a DSE workstation assessment"
  }

  dimension: count_equipped_users {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_equipped_users ;;
    description: "Count of users in this org that we have equipped with anything"
  }

  dimension: count_laptop_equipped_users {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_laptop_equipped_users ;;
    description: "Count of users in this org that we have equipped with a laptop"
  }

  dimension: count_managers {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_managers ;;
    description: "Count of manager role users in this org"
  }

  dimension: count_managers_logged_in {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_managers_logged_in ;;
    description: "Count of manager role users in this org that have logged in at least once"
  }

  dimension: count_managers_logged_in_more_then_once {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_managers_logged_in_more_then_once ;;
    description: "Count of manager role users in this org that have logged in more than once"
  }

  dimension: count_users_first_three_months {
    type: number
    group_label: "Users"
    sql: ${TABLE}.count_users_first_three_months ;;
    description: "Count of users in this org three months after they onboarded"
  }

  dimension: country_penetration {
    type: string
    group_label: "Location"
    sql: ${TABLE}.country_penetration ;;
    description: "Percentage of the countries in which this organization operates that we have send equipment to"
  }

  dimension: credit_limit_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.credit_limit_amount ;;
    description: "The organizations currency credit limit"
  }

  dimension: days_pursuit_to_first_order {
    type: number
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.days_pursuit_to_first_order ;;
    description: "Day from when we first made contact with a potential customer to them placing their first order"
  }

  dimension: days_pursuit_to_signed {
    type: number
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.days_pursuit_to_signed ;;
    description: "Day from when we first made contact with a potential customer to them signing up to Hofy"
  }

  dimension: days_signed_to_first_order {
    type: number
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.days_signed_to_first_order ;;
    description: "Days between signing terms with Hofy and the customer placing their first order"
  }

  dimension: days_since_onboarded {
    type: number
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.days_since_onboarded ;;
    description: "Days since the customer completed onboarding till today"
  }

  dimension: device_rental_term {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.device_rental_term ;;
    description: "Default term number of months for all new rentals"
  }

  dimension: device_service_length {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.device_service_length ;;
    description: "Default service length for all new contracts"
  }

  dimension: device_tracked_limit {
    type: number
    group_label: "SaaS"
    sql: ${TABLE}.device_tracked_limit ;;
    description: "Max number of devices this org is permitted to track on the Deel IT platform according to their SaaS tier"
  }

  dimension: devices_requiring_config {
    type: string
    group_label: "Config"
    sql: ${TABLE}.devices_requiring_config ;;
    description: "Whether new devices need to be configured before sending to users"
  }

  dimension: devices_with_hofy_agent_installed {
    type: number
    group_label: "Config"
    sql: ${TABLE}.devices_with_hofy_agent_installed ;;
    description: "Whether new devices should have the Deel IT agent pre installed on them"
  }

  dimension: employees_on_hofy {
    type: number
    group_label: "Users"
    sql: ${TABLE}.employees_on_hofy ;;
    description: "Number of employees this organization has on the platform"
  }

  dimension: final_deal_target_amount_gbp {
    type: number
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.final_deal_target_amount_gbp ;;
    description: "Total expected value the sales rep thought wed get from this customer"
  }

  dimension: first_90_days_pct_of_target {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.first_90_days_pct_of_target ;;
    description: "How much of the target deel amount was was within the first 90 days"
  }

  dimension: laptop_config_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.laptop_config_fee_amount ;;
    description: "Standard fee for this client when they require a laptop config"
  }

  dimension: mdm_count {
    type: number
    group_label: "MDM"
    sql: ${TABLE}.mdm_count ;;
    description: "Count of laptops with the MDM software installed"
  }

  dimension: mdm_fee_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.mdm_fee_amount ;;
    description: "Fee charged to this organization per MDM install"
  }

  dimension: number_of_assets {
    type: number
    group_label: "Devices"
    sql: ${TABLE}.number_of_assets ;;
    description: "Number of physical assets, including but not limited to devices and laptops, currently on the system for this organization"
  }

  dimension: number_of_assets_uploaded {
    type: number
    group_label: "Devices"
    sql: ${TABLE}.number_of_assets_uploaded ;;
    description: "Number of physical assets uploaded to the system by this organization"
  }

  dimension: number_of_devices {
    type: number
    group_label: "Devices"
    sql: ${TABLE}.number_of_devices ;;
    description: "Number of devices (including laptops) this organization has on the system"
  }

  dimension: number_of_devices_added_last_6m {
    type: number
    group_label: "Devices"
    sql: ${TABLE}.number_of_devices_added_last_6m ;;
    description: "Number of devices this org has added in the last 6 calendar months"
  }

  dimension: number_of_devices_uploaded {
    type: number
    group_label: "Devices"
    sql: ${TABLE}.number_of_devices_uploaded ;;
    description: "Number of devices this org has uploaded in the last 6 calendar months"
  }

  dimension: org__laptop_config__tcv_first_90days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org__laptop_config__tcv_first_90days_gbp ;;
    description: "Laptop config TCV booked in the first 90 days on the platform"
  }

  dimension: org__mdm__tcv_first_90days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org__mdm__tcv_first_90days_gbp ;;
    description: "MDM TCV booked in the first 90 days on the platform"
  }

  dimension: org__store_and_reuse__tcv_first_90days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org__store_and_reuse__tcv_first_90days_gbp ;;
    description: "Store and reuse TCV booked in the first 90 days on the platform"
  }

  dimension: org_tcv_all_time_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_all_time_gbp ;;
    description: "All time TCV booked by the org in GBP"
  }

  dimension: org_tcv_all_time_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_all_time_usd ;;
    description: "All time TCV booked by the org in USD"
  }

  dimension: org_tcv_first_30days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_first_30days_gbp ;;
    description: "Total TCV booked in first 30 days on the platform in GBP"
  }

  dimension: org_tcv_first_56days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_first_56days_gbp ;;
    description: "Total TCV booked in first 56 days on the platform in GBP"
  }

  dimension: org_tcv_first_56days_usd {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_first_56days_usd ;;
    description: "Total TCV booked in first 56 days on the platform in USD"
  }

  dimension: org_tcv_first_7days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_first_7days_gbp ;;
    description: "Total TCV booked in first 7 days on the platform in GBP"
  }

  dimension: org_tcv_first_90days_gbp {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.org_tcv_first_90days_gbp ;;
    description: "Total TCV booked in first 90 days on the platform in GBP"
  }

  dimension: pct_employees_on_hofy {
    type: number
    group_label: "Users"
    sql: ${TABLE}.pct_employees_on_hofy ;;
    description: "Given an estimate for how many employees this company has what percentage of them have user accounts on the platform"
  }

  dimension: rental_cancellation_discount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.rental_cancellation_discount ;;
    description: "Pre agreed discount for this customer when they want to cancel a rental"
  }

  dimension: tcv_gbp_per_user_equipped {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.tcv_gbp_per_user_equipped ;;
    description: "TCV booked per equipped user in GBP"
  }

  dimension: auto_approval_enabled {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.auto_approval_enabled ;;
    description: "Whether the organization requires all employee orders to be manually approved or automatically approved"
  }

  dimension: device_has_extended_service {
    type: yesno
    group_label: "Contracts"
    sql: ${TABLE}.device_has_extended_service ;;
    description: "Whether this organizatoin adds extended service to all contract by default"
  }

  dimension: device_has_extended_warranty {
    type: yesno
    group_label: "Contracts"
    sql: ${TABLE}.device_has_extended_warranty ;;
    description: "Whether this organizatoin adds extended warranty to all contract by default"
  }

  dimension: device_service_has_loaner {
    type: yesno
    group_label: "Contracts"
    sql: ${TABLE}.device_service_has_loaner ;;
    description: "Whether this organization pays for the loaner service by default"
  }

  dimension: has_device_config_requirements {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_device_config_requirements ;;
    description: "Whether the organization required devices be configured before dispatch to users"
  }

  dimension: has_enabled_hris {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_enabled_hris ;;
    description: "Whether this organizatoin has enabled and HRIS integration"
  }

  dimension: has_non_manager_orders {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_non_manager_orders ;;
    description: "Whether this organization lets people who are not managers place equipment orders"
  }

  dimension: has_salesforce_account {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_salesforce_account ;;
    description: "Whether the organization has a legacy Hofy salesforce account"
  }

  dimension: has_uploaded_own_assets {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_uploaded_own_assets ;;
    description: "Whether the organization has uploaded its own assets to the platform"
  }

  dimension: has_used_asset_clearance {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_used_asset_clearance ;;
    description: "Whether the organization has ever used the asset clearance service"
  }

  dimension: has_used_data_erasure {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_used_data_erasure ;;
    description: "Whether the organization has ever used the data erasure service"
  }

  dimension: has_used_rentals {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_used_rentals ;;
    description: "Whether the organization has ever taken out a rental contract"
  }

  dimension: has_used_store_and_reuse {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.has_used_store_and_reuse ;;
    description: "Whether the organization has ever used the store and reuse service"
  }

  dimension: host_agent_enabled {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.host_agent_enabled ;;
    description: "Whether this organization currently has the host agent enabled"
  }

  dimension: is_currently_inactive {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.is_currently_inactive ;;
    description: "Whether the organizatoin is currently set to inactive on the platform"
  }

  dimension: is_deel {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.is_deel ;;
    description: "Whether the organization is deel itself"
  }



  dimension: is_self_service {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.is_self_service ;;
    description: "Whether the organization permits users to be self service"
  }

  dimension: is_self_sign_up {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.is_self_sign_up ;;
    description: "Whether the organization was onboarded using the legacy self service experiment"
  }

  dimension: manager_only_organization {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.manager_only_organization ;;
    description: "Whether this organization only allows managers to place equipment orders"
  }

  dimension: mdm_enabled {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.mdm_enabled ;;
    description: "Whether or not this organiztion uses MDM"
  }

  dimension: org_has_duplicate_salesforce_accounts {
    type: yesno
    group_label: "Legacy Salesforce"
    sql: ${TABLE}.org_has_duplicate_salesforce_accounts ;;
    description: "Whether the org has suspected duplicate accounts in legacy hofy salesforce"
  }

  dimension: service_desk_enabled {
    type: yesno
    group_label: "Service Uptake"
    sql: ${TABLE}.service_desk_enabled ;;
    description: "Whether this organization has enabled the service desk feature"
  }

  dimension: welcome_packs_enabled {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.welcome_packs_enabled ;;
    description: "Whether this org sends out welcome packs to new users"
  }

  dimension: num_users_on_free_policy {
    type: number
    group_label: "IT Seat"
    sql: ${TABLE}.num_users_on_free_policy ;;
    description: "Number of users on the free seat policy"
  }

  dimension: num_users_on_paid_policy {
    type: number
    group_label: "IT Seat"
    sql: ${TABLE}.num_users_on_paid_policy ;;
    description: "Number of users on the free paid policy"
  }

  dimension: is_mdm_enabled {
    type: yesno
    group_label: "MDM"
    sql: ${TABLE}.is_mdm_enabled ;;
    description: "Whether MDM is enabled for this organization"
  }

  dimension: is_mdm_managed {
    type: yesno
    group_label: "MDM"
    sql: ${TABLE}.is_mdm_managed ;;
    description: "Whether MDM is managed for this organization"
  }

  dimension: is_platform_enabled {
    type: yesno
    group_label: "MDM"
    sql: ${TABLE}.is_platform_enabled ;;
    description: "Whether platform is enabled for this organization"
  }

  dimension: is_platform_managed {
    type: yesno
    group_label: "MDM"
    sql: ${TABLE}.is_platform_managed ;;
    description: "Whether platform is managed for this organization"
  }

  dimension: is_identity_enabled {
    type: yesno
    group_label: "MDM"
    sql: ${TABLE}.is_identity_enabled ;;
    description: "Whether identity is enabled for this organization"
  }

  dimension: is_identity_managed {
    type: yesno
    group_label: "MDM"
    sql: ${TABLE}.is_identity_managed ;;
    description: "Whether identity is managed for this organization"
  }

  dimension_group: first_mdm_enabled_at {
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
    sql: ${TABLE}.first_mdm_enabled_at ;;
    description: "Timestamp when MDM was first enabled for this organization"
  }

  dimension_group: first_platform_enabled_at {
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
    sql: ${TABLE}.first_platform_enabled_at ;;
    description: "Timestamp when platform was first enabled for this organization"
  }

  dimension_group: first_identity_enabled_at {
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
    sql: ${TABLE}.first_identity_enabled_at ;;
    description: "Timestamp when identity was first enabled for this organization"
  }

  dimension_group: last_mdm_disabled_at {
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
    sql: ${TABLE}.last_mdm_disabled_at ;;
    description: "Timestamp when MDM was last disabled for this organization"
  }

  dimension_group: last_platform_disabled_at {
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
    sql: ${TABLE}.last_platform_disabled_at ;;
    description: "Timestamp when platform was last disabled for this organization"
  }

  dimension_group: last_identity_disabled_at {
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
    sql: ${TABLE}.last_identity_disabled_at ;;
    description: "Timestamp when identity was last disabled for this organization"
  }

  dimension_group: cohort_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cohort_start_date ;;
    description: "For this organizations birth cohort which month were they born in (placed first order)"
  }

  dimension_group: contract_signed_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_signed_date ;;
    description: "The date the customer organization signed the contract. Not the same as the first  date they incurred revenue. In Hofy data model this means the same as the day the deal was Won. Useful for cohort bucketing."
  }

  dimension_group: created_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_date ;;
    description: "Date for when this organization was created in the system"
  }

  dimension_group: customer_since {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customer_since ;;
    description: "Date since which this organization has been a customer"
  }

  dimension_group: first_order_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_order_date ;;
    description: "Date this organization placed its first order"
  }

  dimension_group: handover_date {
    type: time
    group_label: "Legacy Salesforce"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.handover_date ;;
    description: "Date the organization was handed over from the sales team to the customer success team"
  }

  dimension_group: opportunity_close_date {
    type: time
    group_label: "Legacy Salesforce"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opportunity_close_date ;;
    description: "Date the original opportunity for this organization was closed in the legacy hofy salesforce"
  }

  dimension_group: pursuit_started_date {
    type: time
    group_label: "Legacy Salesforce"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.pursuit_started_date ;;
    description: "Date our sales team first made contact with the organization"
  }

  dimension_group: pursuit_started_quarter {
    type: time
    group_label: "Legacy Salesforce"
    timeframes: [
      quarter,
      year
    ]
    sql: ${TABLE}.pursuit_started_quarter ;;
    description: "The calendar quarter in which we first made contact with this organization"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for when this organization was created in the system"
  }

#}

}
