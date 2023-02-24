include: "/looker/views/dbt_success/base/churn_and_retention.view.lkml"

view: +churn_and_retention {



# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Retention Metrics start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

# Contract Level Churn and Retention Measures
  measure: contracts_retention {
    label: "% Contracts Retention"
    group_label: "Retention Measures"
    description: "Percentage of contracts that are retained at the end of a period, out of the contracts present at the beginning of the period. Contract Retention will decrease as contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention.count_contracts_retained} / nullif(${churn_and_retention.count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Organization Contract Details"  url: "{{ organization_contract_details._link }}&sorts=churn_and_retention.count_contracts_retained+desc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_MRR_details._link }}&f[churn_and_retention.contract_activity_type]<>\"no payment\""}
  }

  measure: contracts_churn {
    label: "% Contracts Churn"
    group_label: "Retention Measures"
    description: "Percentage of contracts that churned, out of the contracts present at the beginning of the period. Contracts are considered churned when they move to no payment activity."
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention.count_contracts_no_payment} / nullif(${churn_and_retention.count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Organization Contract Details"  url: "{{ organization_contract_details._link }}&sorts=churn_and_retention.count_contracts_no_payment+desc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"no payment\"&sorts=churn_and_retention.count_contracts_no_payment+desc"}
    link: {
      label: "Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ contracts_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_and_retention.contract_type_group+desc&pivots=churn_and_retention.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: contracts_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, count_contracts_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    group_label: "Retention Measures"
    description: "Percentage of MRR that is retained at the end of a period, out of the MRR present at the beginning of the period. MRR Retention will decrease as paying contracts move to the no payment activity type."
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention.sum_mrr_retained} / nullif(${churn_and_retention.sum_mrr_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Organization MRR Details"  url: "{{ organization_MRR_details._link }}&sorts=churn_and_retention.sum_mrr_retained+desc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_MRR_details._link }}&f[churn_and_retention.contract_activity_type]<>\"no payment\""}
  }

  measure: mrr_churn {
    label: "% MRR Churn"
    group_label: "Retention Measures"
    description: "Percentage of MRR that churned, out of the MRR present at the beginning of the period. Churn accounts for MRR lost by no payment contracts."
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention.sum_mrr_no_payment} / nullif(${churn_and_retention.sum_mrr_expected},0)   ;;
    link: {label: "MRR Churn by CSM"  url: "{{ CSM_MRR_details._link }}&sorts=churn_and_retention.mrr_churn+desc"}
    link: {label: "MRR Churn by Organization"  url: "{{ org_MRR_details._link }}&sorts=churn_and_retention.mrr_churn+desc"}
    link: {
      label: "MRR Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ mrr_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_and_retention.contract_type_group+desc&pivots=churn_and_retention.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Organization MRR Details"  url: "{{ organization_MRR_details._link }}&sorts=churn_and_retention.sum_mrr_no_payment+asc"}
    link: {label: "Contract MRR Details"      url: "{{ contract_MRR_details._link }}&f[churn_and_retention.contract_activity_type]=\"no payment\"&sorts=churn_and_retention.sum_mrr_no_payment+asc"}
  }

  measure: CSM_MRR_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, mrr_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_MRR_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, mrr_churn]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    group_label: "Retention Measures"
    description: "Percentage of expected MRR that was realized. This accounts for all changes in revenue (such as at risk contracts and FX changes)."
    type:  number
    value_format_name: percent_2
    sql:
    (${churn_and_retention.sum_mrr_expected} + ${churn_and_retention.sum_mrr_upsell} + ${churn_and_retention.sum_mrr_price_up} - ${churn_and_retention.sum_mrr_price_down} + ${churn_and_retention.sum_mrr_flat} - ${churn_and_retention.sum_mrr_no_payment} - ${churn_and_retention.sum_mrr_at_risk})
    / nullif(${churn_and_retention.sum_mrr_expected},0);;
    link: {label: "NRR by CSM"  url: "{{ CSM_NRR_details._link }}&sorts=churn_and_retention.net_revenue_retention+desc"}
    link: {label: "NRR by Organization"  url: "{{ org_NRR_details._link }}&sorts=churn_and_retention.net_revenue_retention+desc"}
    link: {
      label: "NRR by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\", \"show_value_labels\" : true}' %}
      {{ nrr_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_and_retention.contract_type_group+desc&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Organization MRR Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract MRR Details"      url: "{{ contract_MRR_details._link }}"}
  }

  measure: CSM_NRR_details {
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, net_revenue_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: org_NRR_details {
    drill_fields: [customer_success_manager.user_name, organization_id, dim_organization.company_name, net_revenue_retention]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: nrr_by_contract_type_group {
    drill_fields: [contract_type_group, sum_mrr_upsell, sum_mrr_price_up, sum_mrr_flat, sum_mrr_price_down, sum_mrr_at_risk, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  # organization Level Churn and Retention Measures
  measure: logo_retention {
    label: "% Logo Retention"
    group_label: "Retention Measures"
    description: "Percentage of organization that are retained, out of the organizatons present at the beginning of the period."
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention.count_orgs_retained} / nullif(${churn_and_retention.count_orgs_expected},0)   ;;
    link: {label: "Churn Organization MRR Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]<>\"churn\"&sorts=churn_and_retention.sum_mrr_retained+desc"}
  }

  measure: logo_churn {
    label: "% Logo Churn"
    group_label: "Retention Measures"
    description: "Percentage of organization that are churned, out of the organizatons present at the beginning of the period."
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_retention.count_orgs_churned} / nullif(${churn_and_retention.count_orgs_expected},0)   ;;
    link: {
      label: "Logo Churn by CS Tier"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ orgs_churn_by_cs_tier._link }}&vis_config={{ vis_config | encode_uri }}&sorts=dim_organization.csm_tier+desc&toggle=dat,pik,vis&limit=20"
    }
    link: {label: "Churn Organization MRR Details"      url: "{{ organization_MRR_details._link }}&f[churn_and_retention.organization_activity_type]=\"churn\"&sorts=churn_and_retention.sum_mrr_no_payment+asc"}
  }

  measure: orgs_churn_by_cs_tier {
    drill_fields: [dim_organization.csm_tier, count_orgs_churned]
    hidden:yes
    sql: 1=1 ;;
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Retention Metrics end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------










# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn Reasons start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: has_churned_reason_or_sub_reason {
    group_label: "Organization Dimensions"
    type: yesno
    hidden: no
    sql: ${churned_reason} is not null or ${churned_sub_reason} is not null ;;
  }

  dimension: is_churned_reason_addressable {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${churned_addressable} = 'Addressable' ;;
  }

  measure: count_orgs_churned_w_reason {
    label: "Count Orgs Churned with Churn Reason"
    group_label: "Organization Measures"
    description: "This is the count of organizations that have either a churn reason or churn sub reason that is not null."
    filters: [has_churned_reason_or_sub_reason: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: count_orgs_churned_w_addressable_reason {
    label: "Count Orgs Churned with Addressable Reason"
    group_label: "Organization Measures"
    description: "This is the count of organizations that have an addressable churn reason."
    filters: [has_churned_reason_or_sub_reason: "yes", is_churned_reason_addressable: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: sum_mrr_churned_w_reason {
    label: "Sum MRR No Payment with Churn Reason"
    group_label: "MRR Measures"
    description: "This is the sum of MRR that churned during an organization churn, and we recorded either a churn reason or churn sub reason."
    hidden: yes
    filters: [has_churned_reason_or_sub_reason: "yes"]
    type: sum
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: pct_churned_mrr_reasons_provided {
    group_label: "MRR Measures"
    label: "% MRR Churned with Churn Reason"
    description: "This is the percent of churned MRR that occurred during an organization churn and we recorded either a churn reason or subreason provided."
    type: number
    value_format_name: percent_2
    sql: ${sum_mrr_churned_w_reason} / nullif(${sum_mrr_no_payment}, 0) ;;
  }

  measure: pct_orgs_churned_w_reason {
    group_label: "Organization Measures"
    label: "% Orgs Churned with Churn Reason"
    description: "This is the percent of churned organization instances that we have a churn reason or subreason provided."
    type: number
    value_format_name: percent_2
    sql: ${count_orgs_churned_w_reason} / nullif(${count_orgs_churned}, 0) ;;
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn Reason end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------









# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Cohort start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: month_since_start {
    group_label: "Organization Dimensions"
    description: "Dimension to show the number of months since the organization's first month. If the first month is January, then January has a value of 0, February has a value of 1, and March has a value of 2."
    type: number
    sql: datediff(month, ${org_first_month_date}, ${analysed_month_date});;
  }

  dimension: month_since_start_groups {
    hidden:  yes
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 3 then '2) Onboarding Phase (1-3)' when ${month_since_start} >= 4 and ${month_since_start} <= 6 then '3) Invest Phase (4-6)' when ${month_since_start} >= 7 and ${month_since_start} <= 12 then '4) Grow Phase (7-12)' else '5) Year 2+ Phase' end;;
  }

  dimension: month_since_start_groups_sales {
    hidden: yes
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 2 then '2) Onboarding Phase (1-2)' when ${month_since_start} >= 3 and ${month_since_start} <= 4 then '3) Invest Phase (3-4)' when ${month_since_start} >= 5 and ${month_since_start} <= 12 then '4) Grow Phase (5-12)' else '5) Year 1+ Phase' end;;
  }

  # -------------- Cohort Parameters ---------------

  parameter: cohort_value_type {
    group_label: "Parameters"
    description: "Parameter utilized to switch between Logo Retention, Contract Retention, and MRR Retention."
    type: unquoted
    allowed_value: { label: "Logo Retention" value: "Logo_Retention"}
    allowed_value: { label: "Contract Retention" value: "Contract_Retention"}
    allowed_value: {label: "Revenue Retention" value: "Revenue_Retention"}
  }

  parameter: cohort_phase_type {
    group_label: "Parameters"
    description: "Parameter utilized to switch between cohort phasing. This contains monthly grouping, and custom grouping by CS and Sales."
    type: string
    allowed_value: { value: "Monthly" }
    allowed_value: { value: "CS Phases" }
    allowed_value: { value: "Sales Phases" }
  }

  # -------------- Cohort Dynamic Fields ---------------

  measure: cohort_field_numer {
    group_label: "Retention Measures - Cohort"
    label: "Cohort Numer Dynamic"
    description: "Dynamic field based on cohort_value_type parameter. Will show either count_contracts_realized, sum_mrr_realized, or count_orgs_active."
    label_from_parameter: cohort_value_type
    type: number
    sql:  {% if cohort_value_type._parameter_value == 'Contract_Retention' %}
            ${count_contracts_realized}
          {% elsif cohort_value_type._parameter_value == 'Revenue_Retention' %}
            ${sum_mrr_realized}
          {% elsif cohort_value_type._parameter_value == 'Logo_Retention' %}
            ${count_orgs_active}
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }

  measure: cohort_field_denom {
    group_label: "Retention Measures - Cohort"
    label: "Cohort Denom Dynamic"
    description: "Dynamic field based on cohort_value_type parameter. Will show either count_contracts_new, sum_mrr_new, or count_orgs_new."
    label_from_parameter: cohort_value_type
    type: number
    sql:  {% if cohort_value_type._parameter_value == 'Contract_Retention' %}
            ${count_contracts_new}
          {% elsif cohort_value_type._parameter_value == 'Revenue_Retention' %}
            ${sum_mrr_new}
          {% elsif cohort_value_type._parameter_value == 'Logo_Retention' %}
            ${count_orgs_new}
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }

  dimension: monthly_ordering {
    hidden: yes
    type:  number
    label_from_parameter: cohort_phase_type
    sql:
          {% if cohort_phase_type._parameter_value == "'Monthly'" %}
            ${month_since_start}
          {% else %}
            NULL
          {% endif %} ;;
  }

  dimension: month_since_param {
    group_label: "Dynamic Fields"
    label: "Month Since Start Dynamic"
    description: "Dynamic field based on cohort_phase_type parameter. Will show either months_since_start, month_since_start_groups, or month_since_start_groups_sales."
    label_from_parameter: cohort_phase_type
    sql:
          {% if cohort_phase_type._parameter_value == "'Monthly'" %}
            ${month_since_start}
          {% elsif cohort_phase_type._parameter_value == "'CS Phases'" %}
            ${month_since_start_groups}
          {% elsif cohort_phase_type._parameter_value == "'Sales Phases'" %}
            ${month_since_start_groups_sales}
          {% else %}
            NULL
          {% endif %} ;;
    order_by_field: monthly_ordering
  }


# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Cohort end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------














# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn/Return start
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  measure: count_orgs_churn_and_return{
    group_label: "Retention Measures - Churn/Return"
    label: "Count Churn and Return Orgs"
    description: "Count of churn instances that were NOT the organizations final churn event."
    filters: [is_org_churn_final: "no", organization_activity_type: "churn"]
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
  }
  measure: count_orgs_churn_final {
    group_label: "Retention Measures - Churn/Return"
    description: "Count of churn instances that were the organizations final churn event."
    label: "Count Churn Final Orgs"
    filters: [is_org_churn_final: "yes", organization_activity_type: "churn"]
    type: sum_distinct
    sql: ${TABLE}."ORGS_CHURNED" ;;
    sql_distinct_key: ${org_key} ;;
  }

  measure: org_churn_and_return_rate{
    label: "% Logo Churn and Return"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of NON-final churn instances, out of all instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_and_return} / nullif(${count_orgs_expected},0)   ;;
  }
  measure: org_churn_final_rate {
    label: "% Logo Churn Final"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of final churn instances, out of all instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_final} / nullif(${count_orgs_expected},0)   ;;
  }

  measure: org_churn_and_return_rate_adjusted{
    label: "% Logo Churn and Return Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of NON-final churn instances, out of churn instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_and_return} / nullif(${count_orgs_churned},0)   ;;
  }
  measure: org_churn_final_rate_adjusted {
    label: "% Logo Churn Final Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of final churn instances, out of churn instances."
    type:  number
    value_format_name: percent_2
    sql: ${count_orgs_churn_final} / nullif(${count_orgs_churned},0)   ;;
  }

  measure: sum_mrr_churn_and_return{
    group_label: "Retention Measures - Churn/Return"
    label: "Sum Churn and Return MRR"
    description: "Sum of MRR no payment, for instances where the contract returned at a later date."
    filters: [is_contract_churn_final: "no", contract_activity_type: "no payment"]
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }
  measure: sum_mrr_churn_final {
    group_label: "Retention Measures - Churn/Return"
    label: "Sum Churn Final MRR"
    description: "Sum of MRR no payment, for instances where the contract does NOT return at a later date."
    filters: [is_contract_churn_final: "yes", contract_activity_type: "no payment"]
    type: sum
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: mrr_churn_and_return_rate{
    label: "% MRR Churn and Return"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract DOES NOT have a final churn, out of MRR expected."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_and_return} / nullif(${sum_mrr_expected},0)   ;;
  }
  measure: mrr_churn_final_rate {
    label: "% MRR Churn Final"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract has a final churn, out of MRR expected."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_final} / nullif(${sum_mrr_expected},0)   ;;
  }

  measure: mrr_churn_and_return_rate_adjusted{
    label: "% MRR Churn and Return Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract DOES NOT have a final churn, out of MRR no payment."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_and_return} / nullif(${sum_mrr_no_payment},0)   ;;
  }
  measure: mrr_churn_final_rate_adjusted {
    label: "% MRR Churn Final Adjusted"
    group_label: "Retention Measures - Churn/Return"
    description: "Percent of MRR loss where contract has a final churn, out of MRR no payment."
    type:  number
    value_format_name: percent_2
    sql: ${sum_mrr_churn_final} / nullif(${sum_mrr_no_payment},0)   ;;
  }

  dimension: months_to_return_after_churn {
    group_label: "Churn/Return Dimensions"
    description: "Number of months between the previous churn event and the month that an organization returns."
    hidden: yes
    type: number
    sql: datediff(month, ${prev_org_churn_month_date}, ${analysed_month_date});;
  }
  measure: avg_month_to_return_after_churn {
    group_label: "Retention Measures - Churn/Return"
    description: "Average number of months between the previous churn event and the month that an organization returns."
    type: average_distinct
    sql_distinct_key: ${org_key} ;;
    value_format:"0.00"
    sql: ${months_to_return_after_churn} ;;
  }

  dimension_group: org_final_churn {
    group_label: "Churn/Return Dimensions"
    label: "Org Final Churn Date"
    hidden: yes
    type: time
    timeframes: [
      date
    ]
    convert_tz: no
    datatype: date
    sql: case when ${is_org_churn_final} = 'yes' then ${TABLE}."ANALYSED_MONTH" end ;;
  }

  dimension: months_to_final_churn{
    group_label: "Churn/Return Dimensions"
    description: "Number of months between the organization's firt month, and their final churn event."
    hidden: yes
    type: number
    sql: datediff(month, ${org_first_month_date}, ${org_final_churn_date});;
  }
  measure: avg_month_to_final_churn {
    group_label: "Retention Measures - Churn/Return"
    description: "Average number of months between the organization's firt month, and their final churn event."
    type: average_distinct
    sql_distinct_key: ${org_key} ;;
    value_format:"0.00"
    sql: ${months_to_final_churn} ;;
  }

  measure: avg_churn_and_return_mrr {
    group_label: "Retention Measures - Churn/Return"
    description: "Average MRR loss for instances of contract churn (no payment), where the contract returns at a later date."
    type: average
    filters: [is_contract_churn_final: "no", contract_activity_type: "no payment"]
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }
  measure: avg_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return"
    description: "Average MRR loss for instances of contract final churn (no payment)."
    type: average
    filters: [is_contract_churn_final: "yes", contract_activity_type: "no payment"]
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

# --------------------------- START FORECASTING ---------------------

  filter: is_date_recent_3_months{
    description: "Date filter to return yes where the date is in between 7 months ago and 3 months ago."
    type: yesno
    hidden: yes
    sql: ${TABLE}."ANALYSED_MONTH" > DATE_TRUNC('month', GETDATE()) - interval '7 month' and ${TABLE}."ANALYSED_MONTH" < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  # ------------- "Recent" fields are for performing table calculations ------------------------------------
  measure: recent_count_distinct_months {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of unique months included in filtered date range. This only accounts for between 7 months ago and 3 months ago."
    filters: [is_date_recent_3_months: "yes"]
    type: count_distinct
    sql: ${analysed_month_month} ;;
  }

  measure: recent_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum of MRR loss due to contract final churn. This only accounts for between 7 months ago and 3 months ago."
    filters: [is_date_recent_3_months: "yes", is_contract_churn_final: "yes"]
    type: sum
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: recent_churn_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum of MRR loss due to contract churn (final and not final). This only accounts for between 7 months ago and 3 months ago."
    type: sum
    filters: [is_date_recent_3_months: "yes"]
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: recent_churn_final_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of organizations that had a final churn. This only accounts for between 7 months ago and 3 months ago."
    filters: [is_org_churn_final: "yes", is_date_recent_3_months: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: recent_churn_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of organizations that had a churn (final or not final). This only accounts for between 7 months ago and 3 months ago."
    filters: [is_date_recent_3_months: "yes"]
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }
  # ---------------------------------------------------------------------------------------------------------

  # --- MRR

  measure: prior_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum MRR loss for contract final churn. This accounts for date ranges excluding the last 3 months."
    hidden: yes
    filters: [is_contract_churn_final: "yes", is_excluding_last_3_months: "yes"]
    type: sum
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: prior_mrr_at_the_beginning_adjusted {
    description: "Sum MRR present at the beginning of a period. This accounts for date ranges excluding the last 3 months."
    group_label: "Retention Measures - Churn/Return - Forecast"
    hidden: yes
    filters: [is_excluding_last_3_months: "yes"]
    type: sum
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED" ;;
  }

  measure: prior_churn_final_mrr_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of MRR loss where contract has a final churn, out of MRR expected. This accounts for date ranges excluding the last 3 months."
    hidden: yes
    type:  number
    value_format_name: percent_2
    sql: ${prior_churn_final_mrr} / nullif(${prior_mrr_at_the_beginning_adjusted},0) ;;
  }

  measure: forecast_churn_final_mrr {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum MRR loss for contract final churn. This only accounts for the last 3 months ago."
    hidden: yes
    filters: [is_contract_churn_final: "yes", is_excluding_last_3_months: "no"]
    type: sum
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_NO_PAYMENT" ;;
  }

  measure: forecast_mrr_at_the_beginning_adjusted {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Sum MRR present at the beginning of a period. This only accounts for the last 3 months ago."
    hidden: yes
    filters: [is_excluding_last_3_months: "no"]
    type: sum
    precision: 2
    value_format_name: currency_value_format_2dec
    sql: ${TABLE}."MRR_EXPECTED" ;;
  }

  measure: forecast_churn_final_mrr_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of MRR loss where contract has a final churn, out of MRR expected. This only accounts for the last 3 months ago."
    hidden: yes
    type:  number
    value_format_name: percent_2
    sql: ${forecast_churn_final_mrr} / nullif(${forecast_mrr_at_the_beginning_adjusted},0) ;;
  }

  # --- LOGO

  measure: prior_churn_final_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of instances where organization has a final churn. This accounts for date ranges excluding the last 3 months."
    filters: [is_excluding_last_3_months: "yes", is_org_churn_final: "yes"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: prior_orgs_at_the_beginning {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of orgnanizations at the beginning of a period. This accounts for date ranges excluding the last 3 months."
    filters: [is_excluding_last_3_months: "yes"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
  }

  measure: prior_churn_final_logo_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of instances where organization has a final churn, out of expected orgs. This accounts for date ranges excluding the last 3 months."
    type:  number
    hidden: yes
    value_format_name: percent_2
    sql: ${prior_churn_final_logo} / nullif(${prior_orgs_at_the_beginning},0)   ;;
  }

  measure: forecast_churn_final_logo {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of instances where organization has a final churn. This only accounts for the last 3 months ago."
    filters: [is_excluding_last_3_months: "no", is_org_churn_final: "yes"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_CHURNED" ;;
  }

  measure: forecast_orgs_at_the_beginning {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Count of orgnanizations at the beginning of a period. This only accounts for the last 3 months ago."
    filters: [is_excluding_last_3_months: "no"]
    hidden: yes
    type: sum_distinct
    sql_distinct_key: ${org_key} ;;
    sql: ${TABLE}."ORGS_EXPECTED" ;;
  }

  measure: forecast_churn_final_logo_rate {
    group_label: "Retention Measures - Churn/Return - Forecast"
    description: "Percent of instances where organization has a final churn, out of expected orgs. This only accounts for the last 3 months ago."
    hidden: yes
    type:  number
    value_format_name: percent_2
    sql: ${forecast_churn_final_logo} / nullif(${forecast_orgs_at_the_beginning},0)   ;;
  }

  measure: churn_return_graph_logo_1 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Logo 1 Dynamic"
    description: "Dynamic value for to show logo churn only when churn_metric_param is set to logo or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'logo' %}
            ${logo_churn}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${logo_churn}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_logo_2 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Logo 2 Dynamic"
    description: "Dynamic value for to show logo churn, during months prior to last 3, only when churn_metric_param is set to logo or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'logo' %}
            ${prior_churn_final_logo_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${prior_churn_final_logo_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_logo_3 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Logo 3 Dynamic"
    description: "Dynamic value for to show logo churn, during last 3 months, only when churn_metric_param is set to logo or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'logo' %}
            ${forecast_churn_final_logo_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${forecast_churn_final_logo_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_months_1 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph Months 1 Dynamic"
    description: "Dynamic value for to average months to return after churn, only when churn_metric_param is set to monthstillreturn. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00"
    sql:  {% if churn_metric_param._parameter_value == 'monthstillreturn' %}
            ${avg_month_to_return_after_churn}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_1 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph MRR 1 Dynamic"
    description: "Dynamic value for to show MRR churn only when churn_metric_param is set to mrr or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'mrr' %}
            ${mrr_churn}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${mrr_churn}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_2 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph MRR 2 Dynamic"
    description: "Dynamic value for to show MRR churn, during months prior to last 3, only when churn_metric_param is set to mrr or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'mrr' %}
            ${prior_churn_final_mrr_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${prior_churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_3 {
    group_label: "Retention Measures - Churn/Return - Forecast"
    label: "Graph MRR 3 Dynamic"
    description: "Dynamic value for to show MRR churn, during last 3 months, only when churn_metric_param is set to mrr or logomrr. Otherwise null."
    label_from_parameter: churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if churn_metric_param._parameter_value == 'mrr' %}
            ${forecast_churn_final_mrr_rate}
          {% elsif churn_metric_param._parameter_value == 'logomrr' %}
            ${forecast_churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  parameter: churn_metric_param {
    group_label: "Parameters"
    label: "Churn and Return Value Type"
    description: "Parameter utilized to switch beteen metrics. Metrics include logo measure, MRR measures, and Months till return after churn."
    type: unquoted
    allowed_value: {label: "Logo & MRR" value: "logomrr"}
    allowed_value: {label: "Logo" value: "logo"}
    allowed_value: {label: "MRR" value: "mrr"}
    allowed_value: {label: "Avg Months till Return" value: "monthstillreturn"}
  }

# --------------------------- END FORECASTING ---------------------

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Churn/Return end
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------














# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Parameters
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  parameter: grouping {
    group_label: "Parameters"
    label: "CS Grouping"
    description: "Parameter utilized to switch beteen various dimensions based on CS use case."
    type: unquoted
    allowed_value: {label: "Aggregate" value: "none"}
    allowed_value: {label: "CS Tier" value: "cs_tier"}
    allowed_value: {label: "Company Segment" value: "org_segment"}
    allowed_value: {label: "Company Size" value: "org_size"}
    allowed_value: {label: "CSM" value: "csm"}
    allowed_value: {label: "Contract Type" value: "contract_type"}
    allowed_value: {label: "Contract Type Group" value: "contract_type_group"}
  }

  parameter: date_grouping {
    group_label: "Parameters"
    description: "Parameter utilized to switch date granularity between month, quarter, and year."
    type: unquoted
    allowed_value: {label: "Month" value: "month"}
    allowed_value: {label: "Quarter" value: "quarter"}
    allowed_value: {label: "Year" value: "year"}
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Dynamic Fields
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: dynamic_date_field{
    label: "Date Field Dynamic"
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'month' %}
            ${analysed_month_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${analysed_month_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${analysed_month_year}
          {% else %}
            ${analysed_month_month}
          {% endif %} ;;
  }

  dimension: dynamic_grouping {
    group_label: "Dynamic Fields"
    label: "CS Grouping Dynamic"
    description: "Dimension field used to change the grouping field by parameter selection."
    label_from_parameter: grouping
    sql:
          {% if grouping._parameter_value == 'contract_type_group' %}
            ${contract_type_group}
          {% elsif grouping._parameter_value == 'contract_type' %}
            ${contract_type}
          {% elsif grouping._parameter_value == 'org_segment' %}
            ${dim_organization.company_segment}
          {% elsif grouping._parameter_value == 'org_size' %}
            ${dim_organization.company_size}
          {% elsif grouping._parameter_value == 'cs_tier' %}
            ${dim_organization.csm_tier}
          {% elsif grouping._parameter_value == 'none' %}
            'Aggregate'
          {% else %}
            NULL
          {% endif %} ;;
  }






}
