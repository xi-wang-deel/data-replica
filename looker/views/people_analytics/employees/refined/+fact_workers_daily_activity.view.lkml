include: "../base/fact_workers_daily_activity.view.lkml"

view: +fact_workers_daily_activity {

  set: detail {
    fields: [
      worker_id,
      preferred_name,
      contract_oid
    ]
  }

  parameter: enable_manager_filter_str {
    label: "Only Managers or Own Access"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "No"
  }

  dimension: base_date {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: base_quarter {
    group_label: "Dates"
    allow_fill: no
    type: date_quarter
    drill_fields: [detail*]
  }

  dimension: base_month {
    group_label: "Dates"
    allow_fill: no
    type: date_month
    drill_fields: [detail*]
  }

  dimension: base_year {
    group_label: "Dates"
    allow_fill: no
    type: date_year
    drill_fields: [detail*]
  }

  dimension: completion_date {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: contract_start_date {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: start_date {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: termination_end_date {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: et_effective_from {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: et_effective_to {
    group_label: "Dates"
    allow_fill: no
  }

  dimension: department {
    group_label: "Department Group"
  }

  dimension: department_tier_2 {
    group_label: "Department Group"
  }

  dimension: department_tier_3 {
    group_label: "Department Group"
  }

  dimension: department_tier_4 {
    group_label: "Department Group"
  }

  dimension: department_tier_5 {
    group_label: "Department Group"
  }

  dimension: department_tier_6 {
    group_label: "Department Group"
  }

  dimension: department_route {
    group_label: "Department Group"
  }

  dimension: dept_head {
    group_label: "Department Group"
    label: "Department Head"
  }

  dimension: finance_department {
    group_label: "Department Group"
  }

  dimension: business_control {
    group_label: "Department Group"
  }

  dimension: department_top_level {
    group_label: "Department Group"
  }

  dimension: parent_department {
    group_label: "Department Group"
  }

  dimension: contract_id {
    group_label: "IDs"
  }

  dimension: contract_oid {
    group_label: "IDs"
  }

  dimension: hris_profile_id {
    group_label: "IDs"
  }

  dimension: worker_id {
    group_label: "IDs"
  }

  dimension: deel_workers_hris_id {
    group_label: "IDs"
  }

  dimension: was_hired_this_day {
    group_label: "Day Flags"
  }

  dimension: was_job_title_changed_this_day {
    group_label: "Day Flags"
  }

  dimension: was_terminated_this_day {
    group_label: "Day Flags"
  }

  dimension: was_active_first_day_of_month {
    group_label: "Month Flags"
  }

  dimension: was_active_last_day_of_month {
    group_label: "Month Flags"
  }

  dimension: was_hired_this_month {
    group_label: "Month Flags"
  }

  dimension: was_job_title_changed_this_month {
    group_label: "Month Flags"
  }

  dimension: was_terminated_this_month {
    group_label: "Month Flags"
  }

  dimension: was_active_whole_month {
    group_label: "Month Flags"
  }

  dimension: was_active_first_day_of_quarter {
    group_label: "Quarter Flags"
  }

  dimension: was_active_last_day_of_quarter {
    group_label: "Quarter Flags"
  }

  dimension: was_hired_this_quarter {
    group_label: "Quarter Flags"
  }

  dimension: was_job_title_changed_this_quarter {
    group_label: "Quarter Flags"
  }

  dimension: was_terminated_this_quarter {
    group_label: "Quarter Flags"
  }

  dimension: was_active_whole_quarter {
    group_label: "Quarter Flags"
  }

  dimension: was_active_first_day_of_year {
    group_label: "Year Flags"
  }

  dimension: was_active_last_day_of_year {
    group_label: "Year Flags"
  }

  dimension: was_hired_this_year {
    group_label: "Year Flags"
  }

  dimension: was_job_title_changed_this_year {
    group_label: "Year Flags"
  }

  dimension: was_terminated_this_year {
    group_label: "Year Flags"
  }

  dimension: was_active_whole_year {
    group_label: "Year Flags"
  }

  dimension: is_amendment_extrapolated {
    group_label: "General Flags"
  }

  dimension: is_first_amendment {
    group_label: "General Flags"
  }

  dimension: is_key_hire {
    group_label: "General Flags"
  }

  dimension: is_last_row {
    group_label: "General Flags"
  }

  dimension: is_manager {
    group_label: "General Flags"
  }

  dimension: is_future_contract {
    group_label: "General Flags"
  }

  dimension: base_annual_compensation {
    group_label: "Monetary Information"
  }

  dimension: et_annualized_compensation_estimated {
    group_label: "Monetary Information"
  }

  dimension: et_annualized_compensation_estimated_usd {
    group_label: "Monetary Information"
  }

  dimension: et_compensation_rate {
    group_label: "Monetary Information"
  }

  dimension: et_compensation_rate_usd {
    group_label: "Monetary Information"
  }

  dimension: monthly_benefits_plan_cost_usd {
    group_label: "Monetary Information"
  }

  dimension: monthly_compensation_estimated_usd {
    group_label: "Monetary Information"
  }

  dimension: on_target_bonus_monthly_usd {
    group_label: "Monetary Information"
  }

  dimension: on_target_commission_monthly_usd {
    group_label: "Monetary Information"
  }

  dimension: on_target_commission {
    group_label: "Monetary Information"
  }

  dimension: ote_usd {
    group_label: "Monetary Information"
  }

  dimension: target_annual_bonus {
    group_label: "Monetary Information"
  }

  dimension: worker_cost_usd_estimated {
    group_label: "Monetary Information"
  }

  dimension: acquired_org {
    group_label: "General Information"
  }

  dimension: contract_country {
    group_label: "General Information"
  }

  dimension: contract_country_code {
    group_label: "General Information"
  }

  dimension: contract_type_main {
    group_label: "General Information"
  }

  dimension: flc_multiplier {
    group_label: "General Information"
  }

  dimension: hr_business_partner {
    group_label: "General Information"
  }

  dimension: nationality {
    group_label: "General Information"
  }

  dimension: preferred_name {
    group_label: "General Information"
  }

  dimension: job_title {
    group_label: "General Information"
  }

  dimension: legal_entity_name {
    group_label: "General Information"
  }

  dimension: manager_route {
    group_label: "General Information"
  }

  dimension: termination_type {
    group_label: "Termination Information"
  }

  dimension: termination_impact {
    group_label: "Termination Information"
  }

  dimension: manager_route {
    group_label: "General Information"
  }


  dimension: is_active_today {
    group_label: "General Flags"
  }

  dimension: residence_country {
    group_label: "General Information"
  }
  dimension: unique_key {
    hidden: yes
  }


##################
#---MEASURES-----#
##################

  measure: count_total_workers {
    label: "Total Workers IDs"
    type: count_distinct
    sql: ${worker_id} ;;
    description: "The total number of different worker IDs we had in Deel"
  }

  measure: ote_usd_bom {
    label: "Average Monthly OTE"
    value_format: "#,##0.00"
    type: average
    sql: case when ${was_active_first_day_of_month} then ${ote_usd} else 0 end ;;
  }

  measure: worker_costs_sum {
    label: "Total Worker Costs"
    value_format: "#,##0.00"
    type: sum
    sql: case when ${was_active_first_day_of_month} and date_trunc(month, to_date(${base_date})) = to_date(${base_date}) then ${worker_cost_usd_estimated} else 0 end ;;
    description: "The total estimated worker's cost in USD. Calculated for workers who were active on the first day of a given month."
  }

  measure: count_all_terminations {
    label: "Terminated Workers (Total)"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: case when termination_end_date is not null then ${worker_id} end ;;
    description: "Count of total workers terminated historically"
  }

  measure: count_mtd_terminations {
    label: "Terminated Workers (MTD)"
    group_label: "Headcount - Terminations"
    sql: ${derived_workers_daily_activity.terminated_mtd} ;;
    description: "Count of workers terminated in the month"
  }

  measure: count_qtd_terminations {
    label: "Terminated Workers (QTD)"
    group_label: "Headcount - Terminations"
    sql: ${derived_workers_daily_activity.terminated_qtd} ;;
    description: "Count of terminations quarter-to-date"
  }

  measure: count_ytd_terminations {
    label: "Terminated Workers (YTD)"
    group_label: "Headcount - Terminations"
    sql: ${derived_workers_daily_activity.terminated_ytd} ;;
    description: "Count of terminations year-to-date"
  }

  measure: count_current_active_workers {
    label: "Active Workers"
    group_label: "Headcount - Active"
    type: count_distinct
    sql:
    {% if base_date._is_selected %}
      case when ${was_terminated_this_day} = false then ${worker_id} end
     {% elsif base_month._is_selected %}
       case when ${was_terminated_this_month} = false then ${worker_id} end
     {% elsif base_quarter._is_selected %}
       case when ${was_terminated_this_quarter} = false then ${worker_id} end
     {% elsif base_year._is_selected %}
       case when ${was_terminated_this_year} = false then ${worker_id} end
    {% else %}

    case when ${is_active_today} then ${worker_id} end
    {%% endif %};;
    description: "Count of active workers on the selected date. If no date was selected, it shows the current active workers"
  }

  measure: terminated_workers {
    label: "Terminated Workers"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql:
    {% if base_date._is_selected %}
      case when ${was_terminated_this_day} = true then ${worker_id} end
     {% elsif base_month._is_selected %}
       case when ${was_terminated_this_month} = true then ${worker_id} end
     {% elsif base_quarter._is_selected %}
       case when ${was_terminated_this_quarter} = true then ${worker_id} end
     {% elsif base_year._is_selected %}
       case when ${was_terminated_this_year} = true then ${worker_id} end
    {% else %}

    case when ${was_terminated_this_day} is not null then ${worker_id} end
    {%% endif %};;
    description: "Count of terminated workers (worker ID) on the selected date. If no date was selected, it shows the total terminated workers (worker ID)"
  }


  measure: count_active_workers_beginning_of_month {
    label: "Active Workers (BOM)"
    group_label: "Headcount - Active"
    sql: ${derived_workers_daily_activity.active_beginning_of_month} ;;
    value_format_name: "decimal_0"
    description: "Count of workers active at the beginning of the month"
  }

  measure: count_active_workers_beginning_of_quarter {
    label: "Active Workers (BOQ)"
    group_label: "Headcount - Active"
    sql: ${derived_workers_daily_activity.active_beginning_of_quarter} ;;
    value_format_name: "decimal_0"
    description: "Count of workers active at the beginning of the quarter"
  }

  measure: count_active_workers_beginning_of_year {
    label: "Active Workers (BOY)"
    group_label: "Headcount - Active"
    sql: ${derived_workers_daily_activity.active_beginning_of_year} ;;
    value_format_name: "decimal_0"
    description: "Count of workers active at the beginning of the year"
  }

  measure: count_active_workers_end_of_month {
    label: "Active Workers (EOM)"
    group_label: "Headcount - Active"
    sql: ${derived_workers_daily_activity.active_end_of_month} ;;
    value_format_name: "decimal_0"
    description: "Count of workers active at the end of the month"
  }

  measure: count_active_workers_end_of_quarter {
    label: "Active Workers (EOQ)"
    group_label: "Headcount - Active"
    sql: ${derived_workers_daily_activity.active_end_of_quarter} ;;
    value_format_name: "decimal_0"
    description: "Count of workers active at the end of the quarter"
  }

  measure: count_active_workers_end_of_year {
    label: "Active Workers (EOY)"
    group_label: "Headcount - Active"
    sql: ${derived_workers_daily_activity.active_end_of_year} ;;
    value_format_name: "decimal_0"
    description: "Count of workers active at the end of the year"
  }

  measure: count_voluntary_terminations {
    label: "Voluntary Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: ${worker_id} ;;
    value_format_name: "decimal_0"
    filters: [termination_type: "Voluntary"]
    description: "Count of voluntary terminations"
  }

  measure: count_involuntary_terminations {
    label: "Involuntary Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: ${worker_id} ;;
    value_format_name: "decimal_0"
    filters: [termination_type: "Involuntary"]
    description: "Count of involuntary terminations"
  }

  measure: count_regrettable_terminations {
    label: "Regrettable Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: ${worker_id} ;;
    value_format_name: "decimal_0"
    filters: [termination_impact: "Regrettable"]
    description: "Count of regrettable terminations"
  }

  measure: count_non_regrettable_terminations {
    label: "Non-Regrettable Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: ${worker_id} ;;
    value_format_name: "decimal_0"
    filters: [termination_impact: "Non-regrettable"]
    description: "Count of non-regrettable terminations"
  }

  measure: count_voluntary_regrettable_terminations {
    label: "Voluntary Regrettable Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: ${worker_id} ;;
    value_format_name: "decimal_0"
    filters: [termination_type: "Voluntary", termination_impact: "Regrettable"]
    description: "Count of voluntary and regrettable terminations"
  }

  measure: active_end_of_year {
    sql: ${derived_workers_daily_activity.active_end_of_year} ;;
    value_format_name: "decimal_0"
  }

  measure: active_beginning_of_month {
    sql: ${derived_workers_daily_activity.active_beginning_of_month} ;;
    value_format_name: "decimal_0"
  }

  measure: active_beginning_of_quarter {
    sql: ${derived_workers_daily_activity.active_beginning_of_quarter} ;;
    value_format_name: "decimal_0"
  }

  measure: active_beginning_of_year {
    sql: ${derived_workers_daily_activity.active_beginning_of_year} ;;
    value_format_name: "decimal_0"
  }

  measure: active_end_of_month {
    sql: ${derived_workers_daily_activity.active_end_of_month} ;;
    value_format_name: "decimal_0"
  }

  measure: active_end_of_quarter {
    sql: ${derived_workers_daily_activity.active_end_of_quarter} ;;
    value_format_name: "decimal_0"
  }


}
