include: "/looker/views/people_analytics/base/dim_deel_employees_ssot.view.lkml"
view: +dim_deel_employees_ssot {


  filter: timerange{
    type: date
  }

  dimension: filtered_date {
    type: date
    sql: {% date_start timerange %} ;;
  }
  parameter: group_hybrids{
    type: yesno
  }

  dimension: hris_profile_id {
    group_label: "ID"
  }

  dimension: hris_employment_id {
    group_label: "ID"
  }

  dimension: client_legal_entity_id {
    group_label: "ID"
  }

  dimension: team_id {
    group_label: "ID"
  }

  dimension: contract_oid {
    group_label: "ID"
  }

  dimension: contract_id {
    group_label: "ID"
  }

  dimension: is_primary {
    group_label: "Checks"
  }

  dimension: worker_id {
    group_label: "ID"
  }

  dimension: sfdc_user_id {
    group_label: "ID"
  }

  dimension: is_salesforce_user {
    group_label: "Checks"
  }

  dimension: preferred_first_name {
    group_label: "Personal Information"
  }

  dimension: preferred_last_name {
    group_label: "Personal Information"
  }

  dimension: preferred_name {
    group_label: "Personal Information"
  }

  dimension: legal_first_name {
    group_label: "Personal Information"
  }

  dimension: legal_middle_name {
    group_label: "Personal Information"
  }

  dimension: legal_last_name {
    group_label: "Personal Information"
  }

  dimension: work_email {

  }

  dimension: invite_email {
    group_label: "Personal Information"
  }

  dimension: personal_email {
    group_label: "Personal Information"
  }

  dimension: slack_user_id {
    group_label: "ID"
  }

  dimension: phone_number {
    group_label: "Personal Information"
  }

  dimension: date_of_birth {
    group_label: "Personal Information"
  }

  dimension: birthday {
    group_label: "Personal Information"
  }

  dimension: ssn {
  }

  dimension: passport_number {
  }

  dimension: full_address {
    group_label: "Personal Information"
  }

  dimension: street {
    group_label: "Personal Information"
  }

  dimension: state_province {
    group_label: "Personal Information"
  }

  dimension: city {
    group_label: "Personal Information"
  }

  dimension: residence_country_code {
    group_label: "Personal Information"
  }

  dimension: residence_country {
    group_label: "Personal Information"
  }

  dimension: contract_country_code {

  }

  dimension: contract_country {

  }

  dimension: region_tier {
    group_label: "Personal Information"
  }

  dimension: year_end_compensation_increase_pct {
  }

  dimension: base_pay_currency {
    group_label: "Compensation"
  }

  dimension: base_pay_scale {
    group_label: "Compensation"
  }

  dimension: base_pay_rate {
    group_label: "Compensation"
  }

  dimension: base_annual_compensation {
    group_label: "Compensation"
  }

  dimension_group: bonus_effective_date {
    group_label: "Compensation"
  }

  dimension: bonus_currency {
    group_label: "Compensation"
  }

  dimension: bonus_type {
    group_label: "Compensation"
  }

  dimension: bonus_frequency {
    group_label: "Compensation"
  }

  dimension: target_bonus_amount {
    group_label: "Compensation"
  }

  dimension: target_annual_bonus {
    group_label: "Compensation"
  }

  dimension: target_annual_bonus_pct_base_pay {
    group_label: "Compensation"
  }

  dimension: target_annual_bonus_pct_total_compensation {
    group_label: "Compensation"
  }

  dimension_group: commission_effective_date {
    label: "Commission Effective Date"
  }

  dimension: commission_currency {
    group_label: "Compensation"
  }

  dimension: commission_type {
    group_label: "Compensation"
  }

  dimension: commission_frequency {
    group_label: "Compensation"
  }

  dimension: on_target_commission {
    group_label: "Compensation"
  }

  dimension: commission_pct_base_pay {
    group_label: "Compensation"
  }

  dimension: commission_pct_ote {
    group_label: "Compensation"
  }

  dimension: offer_accepted_date {

  }

  dimension_group: start_date {


  }

  dimension_group: contract_start_date {

  }

  dimension: original_start_date {

  }

  dimension_group: completion_date {

  }

  dimension: status {

  }

  dimension: is_worker_active {
    group_label: "Checks"
  }

  dimension: is_worker_active_today_contract {
    group_label: "Checks"
  }

  dimension: is_contract_active_now {
    group_label: "Checks"
  }

  dimension: tenure_days {

  }

  dimension: tenure_months {

  }

  dimension: tenure_years {

  }

  dimension: contract_type_main {

  }

  dimension: type {

  }

  dimension: overtime_exemption {

  }

  dimension: parent_department {

  }

  dimension: department {
    group_label: "Org Structure"
  }

  dimension: finance_department {
    group_label: "Org Structure"
  }

  dimension: department_top_level {
    group_label: "Org Structure"
  }

  dimension: department_route {
    group_label: "Org Structure"
  }

  dimension: department_tier_2 {
    group_label: "Org Structure"
  }

  dimension: department_tier_3 {
    group_label: "Org Structure"
  }

  dimension: department_tier_4 {
    group_label: "Org Structure"
  }

  dimension: department_tier_5 {
    group_label: "Org Structure"
  }

  dimension: department_tier_6 {
    group_label: "Org Structure"
  }

  dimension: department_tier_7 {
    group_label: "Org Structure"
  }

  dimension: department_tier_8 {
    group_label: "Org Structure"
  }

  dimension: department_tier_9 {
    group_label: "Org Structure"
  }

  dimension: business_control {
    group_label: "Org Structure"
  }

  dimension: hr_business_partner {

  }

  dimension: hrbp_email {

  }

  dimension: team_name {
    group_label: "Org Structure"
  }

  dimension: people_list_group {

  }

  dimension: sfdc_team {
    group_label: "Salesforce"
  }

  dimension: sfdc_products {
    group_label: "Salesforce"
  }

  dimension: sfdc_sales_lead {
    group_label: "Salesforce"
  }

  dimension: is_manager {
    group_label: "Checks"
  }

  dimension: count_direct_reports {
    group_label: "Manager Information"
  }

  dimension: manager_hris_profile_id {
    group_label: "ID"
  }

  dimension: manager_preferred_name {
    group_label: "Manager Information"
  }

  dimension: manager_first_name {
    group_label: "Manager Information"
  }

  dimension: manager_last_name {
    group_label: "Manager Information"
  }

  dimension: manager_work_email {
    group_label: "Manager Information"
  }

  dimension: manager_worker_id {
    group_label: "ID"
  }

  dimension: manager_level_2 {
    group_label: "Manager Information"
  }

  dimension: manager_level_3 {
    group_label: "Manager Information"
  }

  dimension: manager_level_4 {
    group_label: "Manager Information"
  }

  dimension: manager_level_5 {
    group_label: "Manager Information"
  }

  dimension: manager_level_6 {
    group_label: "Manager Information"
  }

  dimension: manager_level_7 {
    group_label: "Manager Information"
  }

  dimension: manager_level_8 {
    group_label: "Manager Information"
  }

  dimension: manager_level_9 {
    group_label: "Manager Information"
  }

  dimension: manager_level_10 {
    group_label: "Manager Information"
  }

  dimension: sales_region {
    group_label: "Sales"
  }

  dimension: sales_subregion {
    group_label: "Sales"
  }

  dimension: sales_segment {
    group_label: "Sales"
  }

  dimension: sales_product_line {
    group_label: "Sales"
  }

  dimension: sales_team {
    group_label: "Sales"
  }

  dimension: seniority_level {

  }

  dimension: job_title {

  }

  dimension: location {

  }

  dimension: duties {

  }

  dimension: weekly_hours {

  }

  dimension: is_termination_addressable {
    group_label: "Checks"
  }

  dimension: termination_reason {
    group_label: "Termination"
  }

  dimension_group: termination_end_date {
    group_label: "Termination"
  }

  dimension: termination_type {
    group_label: "Termination"
  }

  dimension: hris_termination_additional_details {
    group_label: "Termination"
  }

  dimension: termination_impact {
    group_label: "Termination"
  }

  dimension: hris_termination_executed_by {
    group_label: "Termination"
  }

  dimension: hris_termination_severance_amount {
    group_label: "Termination"
  }

  dimension: hris_eligible_for_rehire_reason {

  }

  dimension: hris_is_eligible_for_rehire {
    group_label: "Checks"
  }

  dimension: legal_entity_name {

  }

  dimension: nationality {
    group_label: "Personal Information"
  }

  dimension: ethnicity {
    group_label: "Personal Information"
  }

  dimension: gender {
    group_label: "Personal Information"
  }

  dimension: eeo_reporting_classification {
    group_label: "Personal Information"
  }

  dimension: options_holder_type {

  }

  dimension: timezone {
    group_label: "Personal Information"
  }

  dimension: acquired_org {

  }

  dimension: region {
    group_label: "Personal Information"
  }

  dimension: tshirt_size {
    group_label: "Personal Information"
  }

  dimension: ats_request_number {
    group_label: "Recruiting"
  }

  dimension: source_ats {
    group_label: "Recruiting"
  }

  dimension: is_rehire {
    group_label: "Checks"
  }

  dimension: referred_by {
    group_label: "Recruiting"
  }

  dimension: is_hybrid {
    group_label: "Checks"
  }

  dimension: dietary_restrictions {
    group_label: "Personal Information"
  }

  dimension: language {
    group_label: "Personal Information"
  }

  dimension: min_pto_date_last_4_weeks {

  }

  dimension: max_pto_date_last_4_weeks {

  }

  dimension: is_on_pto_now {
    group_label: "Checks"
  }

  dimension: was_on_pto_in_past_4_weeks {
    group_label: "Checks"
  }

  dimension: has_pto_in_next_4_weeks {
    group_label: "Checks"
  }

  dimension: employment_terms_id {
    group_label: "ID"
  }

  dimension: work_statement_id {
    group_label: "ID"
  }

  dimension: employment_team_id {
    group_label: "ID"
  }

  dimension: employment_term_status {
  }

  dimension: employment_job_title {

  }

  dimension: job_title_clean {

  }

  dimension: seniority_level_clean {

  }

  dimension: scope {

  }

  dimension: et_state {

  }

  dimension: et_country {

  }

  dimension: et_compensation_scale {

  }

  dimension: et_compensation_currency {

  }

  dimension: et_compensation_rate {

  }

  dimension: et_annualized_compensation_estimated {

  }

  dimension: et_compensation_rate_usd {

  }

  dimension: et_annualized_compensation_estimated_usd {

  }

  dimension: et_annualized_earnings {

  }

  dimension: et_annualized_earnings_usd {

  }

  dimension: is_active_employment_term {
    group_label: "Checks"
  }

  dimension: is_missing_contract {
    group_label: "Checks"
  }

  dimension: expected_end_date {
    group_label: "Termination"
  }

  dimension: actual_end_date {
    group_label: "Termination"
  }

  dimension: end_date {
    group_label: "Termination"
  }

  dimension: employment_term_effective_date {

  }

  dimension: et_effective_from {

  }

  dimension: et_effective_to {

  }

  dimension: is_future_contract {
    group_label: "Checks"
  }

  dimension: is_worker_active_today_amendment {
    group_label: "Checks"
  }

  dimension: is_worker_active_today_row {
    group_label: "Checks"
  }

  dimension: amendment_order {

  }

  dimension: is_last_record {
    group_label: "Checks"
  }

  dimension: was_active_in_timerange {
    type: yesno
    sql: coalesce(${contract_start_date_date} <= {% date_start timerange %} and
      (${completion_date_date} is null or ${completion_date_date} > {% date_start timerange %}),false) ;;
    description: "Boolean to indicate if a given contract/worker was active in the selected date"
  }

  dimension: active_row_in_given_date {
    label: "Was active row in selected date"
    type: yesno
    group_label: "Checks"
    sql: coalesce(${was_active_in_timerange} and ${et_effective_from}<= {% date_start timerange %} and
      (${et_effective_to} is null or ${et_effective_to} > {% date_start timerange %}),false);;
    description: "Boolean to indicate if a given row (contract + amendment) was active in the selected date"
  }

  measure: collapsed_job_title {
    label: "Collapsed Job Title"
    type:  string
    sql:
     {% if group_hybrids._parameter_value == 'true' %}
       max(max(${job_title})) over (partition by worker_id)
      {% else %}
      ${job_title}
    {% endif %};;
    description: "Use this field together with the 'Group Hybrids' filter to return just one job title for them"
  }

  measure: collapsed_legal_entity {
    label: "Collapsed Legal Entity Name"
    type:  string
    sql: listagg(distinct ${legal_entity_name},' / ') within group (order by  ${legal_entity_name});;
    description: "Use this field together with the 'Group Hybrids' filter to return the list of legal entities for them"
  }

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
    description: "Count of the number of rows"
  }

  measure: number_of_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    drill_fields: [detail*]
    description: "Number of distinct Workers"
  }

  measure: number_of_active_workers_today {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [is_worker_active_today_contract: "yes"]
    drill_fields: [detail*]
    description: "Number of Workers that are active in the current day"
  }

  measure: number_of_terminated_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [is_worker_active_today_contract: "no"]
    drill_fields: [detail*]
    description: "Number of Workers that were terminated. It doesn't take into account multiples contract for the same person"
  }

  measure: number_of_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [detail*]
    description: "Number of distinct Contracts"
  }

  measure: total_annual_base_compensation_usd {
    type: number
    label: "Total Annual Base Compensation in USD"
    sql: SUM(SUM(${et_annualized_compensation_estimated_usd})) OVER (PARTITION BY ${worker_id}) ;;
    value_format: "#,##0.00"
    description: "The total Annual Base Compensation in USD. For hybrid workers it sums all their base compensations"
  }

  measure: total_annual_commission_compensation_usd {
    type: number
    label: "Total Annual Commission Compensation in USD"
    sql: SUM(SUM(${target_commission_amount_estimated_usd})) OVER (PARTITION BY ${worker_id}) ;;
    value_format: "#,##0.00"
    description: "The total Annual Commission Compensation in USD. For hybrid workers it sums all their commission compensations"
  }

  measure: total_annual_bonus_compensation_usd {
    type: number
    label: "Total Annual Bonus Compensation in USD"
    sql: SUM(SUM(${target_bonus_annual_amount_estimated_usd})) OVER (PARTITION BY ${worker_id}) ;;
    value_format: "#,##0.00"
    description: "The total Annual Bonus Compensation in USD. For hybrid workers it sums all their bonus compensations"
  }

  measure: collapsed_contract {
    type: string
    label: "Collapsed Contract Type"
    sql: listagg(distinct ${contract_type_main},' / ') within group (order by  ${contract_type_main});;
    description: "Use this field together with the 'Group Hybrids' filter to return the list of contract types for them"
  }
}
