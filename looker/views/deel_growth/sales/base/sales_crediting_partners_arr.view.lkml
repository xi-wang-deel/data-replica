view: sales_crediting_partners_arr {
  sql_table_name:
   -- if dev -- dev_analytics.sales.sales_crediting_partners_arr
   -- if prod -- analytics.sales.sales_crediting_partners_arr
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Thomas Chan ;;
## Created date: 2025-06-19 ;;
## Updated date: 2025-06-19 ;;
## Description: Sales crediting for Partners ARR ;;

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [uid, account_id, company_name,
        crediting_value_rule, crediting_date, credit_status, credited_mrr, credited_arr,
        partner_account_owner_id, partner_account_owner_name, is_partner_credit_due, partner_crediting_arr
        ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: uid {
    primary_key: yes
    group_label: "Crediting Details"
    label: "UID"
    type: string
    sql: ${TABLE}.uid ;;
    description: "UID created from the comp arr uid and the pro id"
  }

  dimension: account_id {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Account ID linked to this partner relationship"
    link: {
      label: "See it in Salesforce"
      url: "https://deel.lightning.force.com/{{ value }}"
    }
  }

  dimension: company_name {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Name of the company credited"
  }

  dimension: crediting_month_not_used {
    hidden: yes #already in credited date
    type: date
    sql: ${TABLE}.crediting_month ;;
    description: "Date trunc month of the crediting date"
  }

  dimension_group: crediting {
    type: time
    timeframes: [date,month,quarter,year]
    sql: ${TABLE}.crediting_date ;;
    description: "The date used to determine which month to credit the rep. This is either the invoice issued or paid date depending on the product. The definition of which is written in the sales rep contracts. For those that are credited on paid_at it takes the invoice paid at date if the invoice is paid within 48 hours. If it takes longer than this then we take the money_recieved_at date. This is to make sure we only credit when we have the money."
  }

  dimension: first_credit_from_date {
    group_label: "Crediting Details"
    type: date
    sql: ${TABLE}.first_credit_from_date ;;
    description: "The minimum credit_from_date for the account and partner_account_owner.
If the account is a reseller then the credit_from_date is the account creation date.
If it's not a reseller then it's the sales qualified date on the opportunity the PRO is connected to."
  }

  dimension: crediting_window_start_ {
    group_label: "Crediting Details"
    label: "Crediting Window Start"
    type: date
    sql: ${TABLE}.crediting_window_start_ ;;
    description: "Logic to calculate the crediting window to use in downstream tables. If the date is < 01/08/2024 then use the all crediting window start, if there's a ic_crediting_window_start < non_ic_crediting_window_start then use that, otherwise the non_ic_crediting_window_start"
  }

  dimension: crediting_window_end_ {
    group_label: "Crediting Details"
    label: "Crediting Window End"
    type: date
    sql: ${TABLE}.crediting_window_end_ ;;
    description: "Logic to calculate the crediting window to use in downstream tables. If the date is < 01/08/2024 then use the all_crediting_window_end, if there's a non_ic_crediting_window_start < ic_crediting_window_end then start the crediting window again and use the non_ic_crediting_window_end otherwise use the ic_crediting_window_end"
  }

  dimension: credit_window_length {
    group_label: "Crediting Details"
    type: number
    sql: ${TABLE}.credit_window_length ;;
    description: "Number of days between crediting_window_start_ and crediting_window_end_."
  }

  dimension: expansion_crediting_window_end {
    group_label: "Crediting Details"
    type: date
    sql: ${TABLE}.expansion_crediting_window_end ;;
    description: "An extended crediting_window_end by doubling the crediting window length.
Implemented by adding `crediting_window_length` to `crediting_window_end_`."
  }

  dimension: credit_status {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.credit_status ;;
    description: "Status of the credit transaction"
  }

  dimension: revenue_stream_id {
    group_label: "Crediting Details"
    type: number
    sql: ${TABLE}.revenue_stream_id ;;
    description: "The revenue stream ID as defined in the revenue tables"
  }

  dimension: is_first_credit_for_product {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_first_credit_for_product ;;
    description: "True if this credit is on the same date as when the primary product was first credited on this account"
  }

  dimension: revenue_type {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.revenue_type ;;
    description: "Look at the first credit date for each revenue_stream_id, if the crediting date for this credit is after that date then stamped with 'existing product' else 'cross sell'"
  }

  dimension: crediting_value_rule {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.crediting_value_rule ;;
    description: "The sales specific crediting rule: eor_exclusivity, shield_payg, gp_payroll_funding_fee, legal_equity, shield_fixed, eor_mobility, eor_benefits, premium, gp_payroll_employee_fee, peo,engage, hris, us_payroll, contractor_services, background_checks, entity_setup, contractor, contractor_yc_discount, eor_deel pr legal_consulting"
  }

  dimension: primary_product_code {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary product code of the given revenue. It can be eor, cor, ic, etc  "
  }

  dimension: partner_relationship_id {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_relationship_id ;;
    description: "Identifier for a partner relationship in Salesforce"
  }

  dimension: partner_relationship_name {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_relationship_name ;;
    description: "Name in Salesforce of the PRO"
  }

  dimension: partner_account_name {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_account_name ;;
    description: "Name of the partner account"
  }

  dimension: partner_account_owner_id {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_account_owner_id ;;
    description: "Credited partnership manager defined for this partner relationship. Used for ARR crediting"
  }

  dimension: partner_account_owner_name {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_account_owner_name ;;
    description: "The SF name of the rep who owns the partner account associated with the PRO when crediting ARR"
  }

  dimension: partner_account_owner_email {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_account_owner_email ;;
    description: "The SF email of the rep who owns the partner account associated with the PRO when crediting ARR"
  }

  dimension: partner_account_owner_manager_name {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_account_owner_manager_name ;;
    description: "The SF name of the manager of the rep who owns the partner account associated with the PRO when crediting ARR"
  }

  dimension: partner_type {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_type ;;
    description: "Definition between new business or expansion"
  }

  dimension: partner_manager_attribution_value {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_manager_attribution_value ;;
    description: "Percent attribution, used for partner crediting. Ranges from 0 to 1."
  }

  dimension: is_sales_rep_credited {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_sales_rep_credited ;;
    description: "boolean to say if the creidt will be paid out to the rep or not"
  }

  dimension: segment_rev_ops {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.segment_rev_ops ;;
    description: "Account segment as recorded by RevOps"
  }

  dimension: is_sor_extension {
    group_label: "Booleans"
    label: "Is SOR Extension"
    type: yesno
    sql: ${TABLE}.is_sor_extension ;;
    description: "SOR products have a special window crediting extension: MM for 12 months and ENT unbounded for SOR products."
  }

  dimension: is_partner_credit_due {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_partner_credit_due ;;
    description: "Boolean to determine if the partner is due credit:
If is_reseller then true.
If the credit is a new business credit then true.
If is_sor_extension then true.
If the credit is an expansion credit and it's a new product being sold and the partner was involved in sourcing the deal then true.
Else false."
  }

  dimension: partner_account_id {
    group_label: "PRO"
    type: string
    sql: ${TABLE}.partner_account_id ;;
    description: "Account ID for the Partnership account for a given Salesforce account"
  }

#}

##################
#--- MEASURES ---#
##################

#{
  measure: credited_arr {
    label: "Credited ARR"
    type: sum
    sql: ${TABLE}.credited_arr ;;
    value_format_name: usd
    description: "Annual recurring revenue credited"
    drill_fields: [detail*]
  }

  measure: credited_mrr {
    label: "Credited MRR"
    type: sum
    sql: ${TABLE}.credited_mrr ;;
    value_format_name: usd
    description: "Monthly recurring revenue credited"
    drill_fields: [detail*]
  }

  measure: partner_crediting_arr {
    label: "Partner Crediting ARR"
    type: sum
    sql: ${TABLE}.partner_crediting_arr ;;
    value_format_name: usd
    description: "If `is_partner_credit_due` is true, then this multiplies the `credited_arr` by `partner_manager_attribution_value`."
    drill_fields: [detail*]
  }

#}

}
