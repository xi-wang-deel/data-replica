view: dim_ba_benefit_providers {
  sql_table_name:
   -- if dev -- dev_analytics.benefits.dim_ba_benefit_providers
   -- if prod -- analytics.benefits.dim_ba_benefit_providers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:06/23/25;;
## Updated date:06/23/25;;
## Description:This view contains information about benefit providers.

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ba_benefit_provider_id {
    type: string
    sql: ${TABLE}.ba_benefit_provider_id ;;
    description: "PK of the table. Id of the benefit provider"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "The legal entity that uploaded this benefit provider"
  }

  dimension: payroll_report_column_id {
    type: string
    sql: ${TABLE}.payroll_report_column_id ;;
    description: "The employment.payroll_report_column this provider is associated with"
  }

  dimension: benefit_id {
    type: number
    sql: ${TABLE}.benefit_id ;;
    description: "Foreign key referencing the related benefit."
  }

  dimension: carrier_id {
    type: string
    sql: ${TABLE}.carrier_id ;;
    description: "Carrier ID of the benefit provider."
  }

  dimension: old_id {
    type: number
    sql: ${TABLE}.old_id ;;
    description: "Legacy ID of the benefit provider."
  }

  dimension: payroll_mapping_owner {
    type: number
    sql: ${TABLE}.payroll_mapping_owner ;;
    description: "The user profile who made the mapping."
  }

  dimension: benefit_type {
    type: string
    sql: ${TABLE}.benefit_type ;;
    description: "The type of benefit the provider offers"
  }

  dimension: benefit_provider_name {
    type: string
    sql: ${TABLE}.benefit_provider_name ;;
    description: ""
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Benefit Provider country"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Plan cost currency configured for a provider."
  }

  dimension: broker_name {
    type: string
    sql: ${TABLE}.broker_name ;;
    description: "Name of provider broker"
  }

  dimension: website_url {
    type: string
    sql: ${TABLE}.website_url ;;
    description: "The benefit provider's website URL."
  }

  dimension: pricing_info_url {
    type: string
    sql: ${TABLE}.pricing_info_url ;;
    description: "External URL to pricing details for a life insurance provider."
  }

  dimension: quote_banner {
    type: string
    sql: ${TABLE}.quote_banner ;;
    description: "Stores the banner message to be shown on the quote flow."
  }

  dimension: onboarding_banner_for_client {
    type: string
    sql: ${TABLE}.onboarding_banner_for_client ;;
    description: "Stores the onboarding banner message for clients."
  }

  dimension: onboarding_banner_for_employee {
    type: string
    sql: ${TABLE}.onboarding_banner_for_employee ;;
    description: "Stores the onboarding banner message for employees."
  }

  dimension: after_onboarding_banner_for_client {
    type: string
    sql: ${TABLE}.after_onboarding_banner_for_client ;;
    description: "Stores the post onboarding banner message for clients."
  }

  dimension: after_onboarding_banner_for_employee {
    type: string
    sql: ${TABLE}.after_onboarding_banner_for_employee ;;
    description: "Stores the post onboarding banner message for employees."
  }

  dimension: note_title {
    type: string
    sql: ${TABLE}.note_title ;;
    description: "Note title for the benefit provider."
  }

  dimension: note_description {
    type: string
    sql: ${TABLE}.note_description ;;
    description: "Note description for the benefit provider."
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "State of the benefit provider."
  }

  dimension: policy_number {
    type: string
    sql: ${TABLE}.policy_number ;;
    description: "Policy number of the benefit provider."
  }

  dimension: managed_by {
    type: string
    sql: ${TABLE}.managed_by ;;
    description: "Indicates who is managing the benefit provider plan."
  }

  dimension: contribution_settings {
    type: string
    sql: ${TABLE}.contribution_settings ;;
    description: "Shows if the client contribution is required, optional, or forbidden."
  }

  dimension: enrollment_expiration_policy {
    type: string
    sql: ${TABLE}.enrollment_expiration_policy ;;
    description: "Enrollment expiration policy for the benefit."
  }

  dimension: billing_termination_strategy {
    type: string
    sql: ${TABLE}.billing_termination_strategy ;;
    description: "Billing termination strategy for the benefit."
  }

  dimension: coverage_termination_strategy {
    type: string
    sql: ${TABLE}.coverage_termination_strategy ;;
    description: "Coverage termination strategy for the benefit."
  }

  dimension: coverage_start_rule {
    type: string
    sql: ${TABLE}.coverage_start_rule ;;
    description: "The coverage start date rule for the provider."
  }

  dimension: new_benefit_type {
    type: string
    sql: ${TABLE}.new_benefit_type ;;
    description: "New benefit type of the benefit provider."
  }

  dimension: billing_period_rule {
    type: string
    sql: ${TABLE}.billing_period_rule ;;
    description: "The billing period rule for the provider, determining when an employee is first billed for benefits"
  }

  dimension: eligibility_rule {
    type: string
    sql: ${TABLE}.eligibility_rule ;;
    description: "The eligibility rule for the benefit plan, determining when an employee becomes eligible for benefits"
  }

  dimension: eligibility_value {
    type: number
    sql: ${TABLE}.eligibility_value ;;
    description: "The value of the eligibility rule. For example, if the eligibility rule is NUMBER_OF_DAYS, the value is the number of days an employee must be employed to be eligible for benefits"
  }

  dimension: contribution_increase_percentage {
    type: number
    sql: ${TABLE}.contribution_increase_percentage ;;
    description: "Premium percent, displayed as Invoice Increase % on admin platform"
  }

  dimension: benefit_contribution_flat_limit {
    type: number
    sql: ${TABLE}.benefit_contribution_flat_limit ;;
    description: "The benefit contribution flat limit of the benefit provider."
  }

  dimension: franchise_amount {
    type: number
    sql: ${TABLE}.franchise_amount ;;
    description: "The franchise amount of the benefit provider."
  }

  dimension: billing_termination_value {
    type: number
    sql: ${TABLE}.billing_termination_value ;;
    description: "Billing termination day used for cut-off strategy."
  }

  dimension: coverage_termination_value {
    type: number
    sql: ${TABLE}.coverage_termination_value ;;
    description: "Coverage termination day used for cut-off strategy."
  }

  dimension: billing_period_value {
    type: number
    sql: ${TABLE}.billing_period_value ;;
    description: "Benefit provider billing rule value."
  }

  dimension: coverage_start_value {
    type: number
    sql: ${TABLE}.coverage_start_value ;;
    description: "Benefit provider coverage start value."
  }

  dimension: is_administered_by_deel {
    type: yesno
    sql: ${TABLE}.is_administered_by_deel ;;
    description: "Flag indicates if provider is administered by Deel in BanAdmin."
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Flag indicating if the benefit provider is active"
  }

  dimension: is_visible_to_admin_only {
    type: yesno
    sql: ${TABLE}.is_visible_to_admin_only ;;
    description: "Flag indicating if the benefit provider is visible only on Deel Admin"
  }

  dimension: is_plan_price_fixed {
    type: yesno
    sql: ${TABLE}.is_plan_price_fixed ;;
    description: "Whether the life insurance benefit has a fixed plan price."
  }

  dimension: is_unisure {
    type: yesno
    sql: ${TABLE}.is_unisure ;;
    description: "Whether the benefit provider is Unisure."
  }

  dimension: allows_changes_on_coverage {
    type: yesno
    sql: ${TABLE}.allows_changes_on_coverage ;;
    description: "Whether plans provided by the provider are editable by employees or not."
  }

  dimension: are_change_events_allowed_anytime {
    type: yesno
    sql: ${TABLE}.are_change_events_allowed_anytime ;;
    description: "Whether change events are allowed anytime or not (e.g., enroll anytime, opt out anytime)."
  }

  dimension: is_dependents_and_waivers_required {
    type: yesno
    sql: ${TABLE}.is_dependents_and_waivers_required ;;
    description: "Whether plans provided by the provider require dependents and waivers or not."
  }

  dimension: is_available_on_g2n_report {
    type: yesno
    sql: ${TABLE}.is_available_on_g2n_report ;;
    description: "Whether the provider is available on the G2N report."
  }

  dimension: is_processed_as_a_benefit_in_kind {
    type: yesno
    sql: ${TABLE}.is_processed_as_a_benefit_in_kind ;;
    description: "Whether the benefit is processed as a benefit in kind (e.g., invoiced separately)."
  }

  dimension: can_coincide_with_current_month {
    type: yesno
    sql: ${TABLE}.can_coincide_with_current_month ;;
    description: "If the hire date is the first of the month, start benefits on the day of hire."
  }

  dimension: is_qle_applicable {
    type: yesno
    sql: ${TABLE}.is_qle_applicable ;;
    description: "Whether QLE is allowed for a benefit based on country."
  }

  dimension: is_automatic_qle_applicable {
    type: yesno
    sql: ${TABLE}.is_automatic_qle_applicable ;;
    description: "Whether automatic QLE is allowed for a benefit based on the country."
  }

  dimension: is_payroll_mapping_enabled {
    type: yesno
    sql: ${TABLE}.is_payroll_mapping_enabled ;;
    description: "Controls if provider should have payroll component mapping or not."
  }

  dimension: is_global {
    type: yesno
    sql: ${TABLE}.is_global ;;
    description: "Flag indicating whether for the specific benefit type, the provider is offered in more than one country"
  }

  dimension: renewal_date {
    type: date
    sql: ${TABLE}.renewal_date ;;
    description: "Date when provider was renewed in the country"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the benefit provider was created."
  }

  dimension_group: deleted_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.deleted_at ;;
    description: "When the benefit provider was deleted."
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the benefit provider was last updated."
  }

  dimension_group: administered_by_deel_starting_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.administered_by_deel_starting_at ;;
    description: "The date when the benefit started being administered by Deel."
  }

  dimension: coverage_start_date {
    type: date
    sql: ${TABLE}.coverage_start_date ;;
    description: "Start date for benefits coverage."
  }

  dimension: coverage_end_date {
    type: date
    sql: ${TABLE}.coverage_end_date ;;
    description: "End date for benefit coverage."
  }

  dimension_group: payroll_mapping_updated_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.payroll_mapping_updated_at ;;
    description: "Date of last update of payroll component mapping."
  }

#}

}
