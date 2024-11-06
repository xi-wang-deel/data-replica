view: fact_deel_it_bookings {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_bookings
   -- if prod -- analytics.deel_it.fact_deel_it_bookings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/02/24;;
## Updated date:10/02/24;;
## Description:'Total TCV booked or invoice per day per organization per booking type';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    group_label: "Unique Key"
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for Hofy revenue data load on organization, revenue stream and date."
  }

  dimension: contract_addon_id {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.contract_addon_id ;;
    description: "Foreign key for contract addons like service and warranty packages"
  }

  dimension: contract_id {
    type: number
    group_label: "Contracts"
    html: <a href="[https://admin.deel.network/organizations/{{ value }}](https://admin.app.hofy.com/contracts/%7B%7B%20value%20%7D%7D/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Primary key for the contract. Not all bookings are contracts so this field can be null."
  }

  dimension: invoice_entry_id {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.invoice_entry_id ;;
    description: "Foreign key for the invoice entry for this booking. For some booking types (especially custom one off services) the only data point we get for who / what / when / revenue is what shows in the invoice entries."
  }

  dimension: organization_id {
    type: string
    group_label: "Customers"
    html: <a href="[https://admin.deel.network/organizations/{{ value }}](https://admin.app.hofy.com/organizations/%7B%7B%20value%20%7D%7D/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Hofy's internal platform identifier for a customer organization. These are incrementing integers. We have an organization entry for every organization that has ever had an account, including those who do trials and then churn. One organization can have multiple subsidiaries which we refer to in our data model as billing entities."
  }

  dimension: partner_organization_id {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.partner_organization_id ;;
    description: "If this organization was referred by a partner organization, what was their org id."
  }

  dimension: purchase_contract_id {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.purchase_contract_id ;;
    description: "If this booking was for a purchase, the foreign key for that purchase contract."
  }

  dimension: rental_contract_id {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.rental_contract_id ;;
    description: "If this booking was for a rental, the foreign key for that rental contract."
  }

  dimension: salesforce_account_id {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.salesforce_account_id ;;
    description: "If the organization came through salesforce (API customers do not) then the FK for that account."
  }

  dimension: account_executive_owner {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.account_executive_owner ;;
    description: "The account exec owning the customer. Note that AEs typically hand over clients to Account Managers after an initial onboarding."
  }

  dimension: billing_entity_country_name {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.billing_entity_country_name ;;
    description: "The full name for the country where the billing entity for this booking is based"
  }

  dimension: billing_entity_default_country_name {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.billing_entity_default_country_name ;;
    description: "The full name for the country where the parent billing entity for this booking is based"
  }

  dimension: billing_entity_default_country_region {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.billing_entity_default_country_region ;;
    description: "The legacy Hofy Region (UK, US, EU, ROW) for the country where the parent billing entity for this booking is based"
  }

  dimension: billing_entity_region {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.billing_entity_region ;;
    description: "The legacy Hofy Region (UK, US, EU, ROW) for the country where the billing entity for this booking is based"
  }

  dimension: bundle_type {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.bundle_type ;;
    description: "Unbundled or Bundled. Prior to summer 2024 most customer bought Hofy contracts as bundled where services were included in the price. After that we migrated customers to the unbundled style where they could choose add on services (like extended warranty) a la carte."
  }

  dimension: cohort_name {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.cohort_name ;;
    description: "Monthly organization cohort start date as string suitable for chart labels"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.company_size_segment ;;
    description: "Hofys internal banding for customer size segments, included here so we can reconcile reports back to Hofys existing BI reports."
  }

  dimension: customer_acquisition_channel_l1 {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.customer_acquisition_channel_l1 ;;
    description: "Legacy Hofy acquisition channels https://www.notion.so/hofy/Customer-Acquisition-Channels-44fe65c5e7eb43168c1081deed08c99e?pvs=4"
  }

  dimension: customer_success_owner {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.customer_success_owner ;;
    description: "Account manager name"
  }

  dimension: deel_customer_type {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.deel_customer_type ;;
    description: "Whether this customer was Deel, a Deel referal, acquired through the Deel API or was none of these."
  }

  dimension: end_user_country_code {
    type: string
    group_label: "Users"
    sql: ${TABLE}.end_user_country_code ;;
    description: "ISO country code for the location of the end user. If the booking is not attributed to a user then this is null."
  }

  dimension: end_user_country_name {
    type: string
    group_label: "Users"
    sql: ${TABLE}.end_user_country_name ;;
    description: "Country name for the location of the end user. If the booking is not attributed to a user then this is null."
  }

  dimension: end_user_region {
    type: string
    group_label: "Users"
    sql: ${TABLE}.end_user_region ;;
    description: "Legacy Hofy region for the location of the end user. If the booking is not attributed to a user then this is null."
  }

  dimension: hofy_account_owner {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.hofy_account_owner ;;
    description: "The current employee owning this customer. Can change over time as the customer moves through the lifecycle."
  }

  dimension: hofy_opportunity_owner {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.hofy_opportunity_owner ;;
    description: "The original employee who owned the customer opportunity."
  }

  dimension: hofy_sales_territory {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.hofy_sales_territory ;;
    description: "Salesforce territory for the original opportunity."
  }

  dimension: industry_l1 {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.industry_l1 ;;
    description: "Organization industry categorization according to Cognism."
  }

  dimension: industry_l1_top_20 {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.industry_l1_top_20 ;;
    description: "Organization industry categorization according to Cognism, filtered to top 20 and \"other\" values for pretty charts."
  }

  dimension: new_or_expansion_tcv {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.new_or_expansion_tcv ;;
    description: "Whether this booking was from a new customer, or an existing customer. Currently defined as within 3 months of signup, though historically it meant whether the org was managed by an AE or an AM at the time."
  }

  dimension: onboarding_specialist_owner {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.onboarding_specialist_owner ;;
    description: "If a member of the customer success team was assigned to the onboarding, who was it."
  }

  dimension: organization_name {
    type: string
    group_label: "Customers"
    sql: ${TABLE}.organization_name ;;
    description: "Display name of the overarching customer organization."
  }

  dimension: payment_schema {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.payment_schema ;;
    description: "How did this customer choose to pay - upfront, annual, monthly and deposit. Can also be Invoiced, which means we don't offer payment schemas for that product line."
  }

  dimension: product_type {
    type: string
    group_label: "Products"
    sql: ${TABLE}.product_type ;;
    description: "Top level product type - Equipment, Services, Platform, or other."
  }

  dimension: recurring_vs_one_off {
    type: string
    group_label: "Contracts"
    sql: ${TABLE}.recurring_vs_one_off ;;
    description: "Whether the booking automatically recurs."
  }

  dimension: reporting_type {
    type: string
    group_label: "Products"
    sql: ${TABLE}.reporting_type ;;
    description: "Top level reporting type (similar to revenue streams) - rental, purchase, add on, invoiced types."
  }

  dimension: shipment_type {
    type: string
    group_label: "Fulfillment"
    sql: ${TABLE}.shipment_type ;;
    description: "If something was shipped for this booking, was it a delivery (by us / our couriers) or was it drop shipped."
  }

  dimension: shipment_warehouse_country_name {
    type: string
    group_label: "Fulfillment"
    sql: ${TABLE}.shipment_warehouse_country_name ;;
    description: "Country name of the warehouse from which is was shipped."
  }

  dimension: shipment_warehouse_country_region {
    type: string
    group_label: "Fulfillment"
    sql: ${TABLE}.shipment_warehouse_country_region ;;
    description: "Legacy hofy Region name of the warehouse from which is was shipped."
  }

  dimension: shipment_warehouse_name {
    type: string
    group_label: "Fulfillment"
    sql: ${TABLE}.shipment_warehouse_name ;;
    description: "Name of the warehouse from which is was shipped."
  }

  dimension: shipment_warehouse_type {
    type: string
    group_label: "Fulfillment"
    sql: ${TABLE}.shipment_warehouse_type ;;
    description: "Whether the warehouse was hofy main (we own and run it ourselves), hofy partner (someone else runs it on our behalf)"
  }

  dimension: supplier_name {
    type: string
    group_label: "Fulfillment"
    sql: ${TABLE}.supplier_name ;;
    description: "Who did Hofy buy this item from in the first place."
  }

  dimension: tcv_source_type {
    type: string
    group_label: "Products"
    sql: ${TABLE}.tcv_source_type ;;
    description: ""
  }

  dimension: attainment_billing_uplift {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.attainment_billing_uplift ;;
    description: "Percent adjustment on the attainment of rentals and addons billed annually or upfront"
  }

  dimension: attainment_multiplier {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.attainment_multiplier ;;
    description: "Product dependent multiplier applied to convert tcv to attainment"
  }

  dimension: attainment_usd {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.attainment_usd ;;
    description: "The attainment value of this contract or invoice for commission purposes in USD"
  }

  dimension: currency {
    type: string
    group_label: "Sales"
    sql: ${TABLE}.currency ;;
    description: "Currency that the booking was originally made in."
  }

  dimension: fx_rate_to_usd {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.fx_rate_to_usd ;;
    description: "FX rate from original booking currency to USD on the fx rate date"
  }

  dimension: initial_term {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.initial_term ;;
    description: "How long in months this initial booking covered. E.g. a 2 year rental would have a term of 24. Purchases and other one off payments get a value of 1."
  }

  dimension: org_decile_all_time {
    type: number
    group_label: "Customers"
    sql: ${TABLE}.org_decile_all_time ;;
    description: "Bucket showing which decile this org belongs to based on TCV spend."
  }

  dimension: org_decile_monthly {
    type: number
    group_label: "Customers"
    sql: ${TABLE}.org_decile_monthly ;;
    description: "Bucket showing which decile this org belongs to based on TCV spend, limited to the month within which this booking was made."
  }

  dimension: reporting_quarter_reverse_age {
    type: number
    group_label: "Contracts"
    sql: ${TABLE}.reporting_quarter_reverse_age ;;
    description: "How many quarters ago this booking was made, used for pretty charts."
  }

  dimension: tcv {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.tcv ;;
    description: "Total Contract Value. The booked value of the total contract over its lifespan."
  }

  dimension: tcv_discount_usd {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.tcv_discount_usd ;;
    description: "How much discount we gave the customer in USD"
  }

  dimension: tcv_usd {
    type: number
    group_label: "Sales"
    sql: ${TABLE}.tcv_usd ;;
    description: "Total booked TCV in USD"
  }

  dimension: is_deel {
    type: yesno
    group_label: "Customers"
    sql: ${TABLE}.is_deel ;;
    description: "Boolean to filter out bookings from Deel itself (not referals or API customers)"
  }

  dimension: is_shipment_from_hofy_warehouse {
    type: yesno
    group_label: "Fulfillment"
    sql: ${TABLE}.is_shipment_from_hofy_warehouse ;;
    description: "Whether this booking involved a shipment from hofy warehouse, included partner run warehouses."
  }

  dimension: is_shipment_from_main_hofy_warehouse {
    type: yesno
    group_label: "Fulfillment"
    sql: ${TABLE}.is_shipment_from_main_hofy_warehouse ;;
    description: "Whether this booking involved a shipment from one of the three warehouses directly managed by hofy staff."
  }

  dimension: is_shipment_warehouse_in_core_country {
    type: yesno
    group_label: "Fulfillment"
    sql: ${TABLE}.is_shipment_warehouse_in_core_country ;;
    description: "Whether this booking involved a shipment from a warehouse in a Core Country - mainly US, UK and EU."
  }

  dimension: is_within_org_first_3_months {
    type: yesno
    group_label: "Fulfillment"
    sql: ${TABLE}.is_within_org_first_3_months ;;
    description: "Whether this booking occured within the first 3 months of this customer organizations time on the platform."
  }

  dimension_group: cohort_start_date {
    type: time
    label: "Cohort Start "
    group_label: "Customers"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cohort_start_date ;;
    description: "The date based cohort in which this organization placed its first order, given as the date of the first day in that quarter"
  }

  dimension_group: first_order_date {
    type: time
    label: "First Order "
    group_label: "Customers"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_order_date ;;
    description: "Date of first order placed by this organization"
  }

  dimension_group: fx_rate_date {
    type: time
    label: "FX Rate "
    group_label: "Sales"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.fx_rate_date ;;
    description: "Date of the currency conversion for this booking"
  }

  dimension_group: handover_date {
    type: time
    label: "Handover "
    group_label: "Sales"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.handover_date ;;
    description: "Legacy field showing when a customer was handed over from the Account Exec to the account managment team. Defaults to 3 months."
  }

  dimension_group: reporting_date {
    type: time
    label: "Reporting "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "The calendar reporting date for Hofy's revenue and ARR. This is computed daily for products and services for which we have a daily revenue recognition process, and monthly for products and services where we only recognise the revenue at point of invoice."
  }

  dimension_group: reporting_quarter {
    type: time
    label: "Hofy Reporting Quarter "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_quarter ;;
    description: "The Hofy quarter in which the reporting_date falls"
  }

#}

}
