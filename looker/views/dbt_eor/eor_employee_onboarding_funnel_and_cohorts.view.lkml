view: eor_employee_onboarding_funnel_and_cohorts {
  sql_table_name: "DBT_EOR"."EOR_EMPLOYEE_ONBOARDING_FUNNEL_AND_COHORTS"
    ;;

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Parameters
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  parameter: column_dimension_parameter {
    group_label: "Parameters"
    description: "Parameter allows to select interval for cohort analysis. It controls column_dimension."
    type: unquoted
    allowed_value: { label: "Days - since onboarding created" value: "days_since_onboarding_created"}
    allowed_value: { label: "Weeks - since onboarding created" value: "weeks_since_onboarding_created"}
    allowed_value: { label: "Months - since onboarding created" value: "months_since_onboarding_created"}
    allowed_value: { label: "Days - since previous step" value: "days_since_previous_step"}
    allowed_value: { label: "Weeks - since previous step" value: "weeks_since_previous_step"}
    allowed_value: { label: "Months - since previous step" value: "months_since_previous_step"}
    #default_value: "month"
  }

  parameter: row_dimension_parameter {
    group_label: "Parameters"
    description: "Parameter allows to select cohort type for cohort analysis. It controls row_dimension."
    type: unquoted
    allowed_value: { label: "Onboarding created day" value: "onboarding_created_day"}
    allowed_value: { label: "Onboarding created week" value: "onboarding_created_week"}
    allowed_value: { label: "Onboarding created month" value: "onboarding_created_month"}
    allowed_value: { label: "Previous step completion day" value: "previous_onboarding_step_completion_day"}
    allowed_value: { label: "Previous step completion week" value: "previous_onboarding_step_completion_week"}
    allowed_value: { label: "Previous step completion month" value: "previous_onboarding_step_completion_month"}
    allowed_value: { label: "Employment Country" value: "employment_country"}
    allowed_value: { label: "Employment Region" value: "employment_region"}
    allowed_value: { label: "Organization" value: "organization"}
    allowed_value: { label: "Account CSM Segment" value: "account_csm_segment"}
    #default_value: "onboarding_created_month"
  }

  parameter: cohort_value_type_parameter {
    group_label: "Parameters"
    description: "Parameter allows to select what step of onboarding we want to look at. Controls the measure cohort_value_type."
    type: unquoted
    allowed_value: { label: "Step 1" value: "step1"}
    allowed_value: { label: "Step 2" value: "step2"}
    allowed_value: { label: "Step 3" value: "step3"}
    allowed_value: { label: "Step 4" value: "step4"}
    allowed_value: { label: "Step 5" value: "step5"}
    allowed_value: { label: "Step 6" value: "step6"}
    #default_value: "step1"
  }

  parameter: denominator_parameter {
    group_label: "Parameters"
    description: "Parameter allows to decide whether we want to use all onboardings as denominator or only contracts that completed previous onboarding step."
    type: unquoted
    allowed_value: { label: "Previous step completed = 100%" value: "previous_step_completed"}
    allowed_value: { label: "All onboardings = 100%" value: "all_onboardings"}
    #default_value: "all_onboardings"
  }


# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Cohorts - dimensions and measures
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: dynamic_date {
    type: string
    sql:
      {% if row_dimension_parameter._parameter_value == 'onboarding_created_month' %}
        ${step0_client_signed_sow_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'onboarding_created_week' %}
        ${step0_client_signed_sow_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'onboarding_created_day' %}
        ${step0_client_signed_sow_timestamp_date}

      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month' and cohort_value_type_parameter._parameter_value == 'step1' %}
        ${step0_client_signed_sow_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week' and cohort_value_type_parameter._parameter_value == 'step1' %}
        ${step0_client_signed_sow_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' and cohort_value_type_parameter._parameter_value == 'step1' %}
        ${step0_client_signed_sow_timestamp_date}

      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month' and cohort_value_type_parameter._parameter_value == 'step2' %}
        ${step1_employee_clicked_activation_link_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week' and cohort_value_type_parameter._parameter_value == 'step2' %}
        ${step1_employee_clicked_activation_link_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' and cohort_value_type_parameter._parameter_value == 'step2' %}
        ${step1_employee_clicked_activation_link_timestamp_date}

      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month' and cohort_value_type_parameter._parameter_value == 'step3' %}
        ${step2_additional_details_provided_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week' and cohort_value_type_parameter._parameter_value == 'step3' %}
        ${step2_additional_details_provided_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' and cohort_value_type_parameter._parameter_value == 'step3' %}
        ${step2_additional_details_provided_timestamp_date}

      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month' and cohort_value_type_parameter._parameter_value == 'step4' %}
        ${step3_additional_details_approved_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week' and cohort_value_type_parameter._parameter_value == 'step4' %}
        ${step3_additional_details_approved_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' and cohort_value_type_parameter._parameter_value == 'step4' %}
        ${step3_additional_details_approved_timestamp_date}

      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month' and cohort_value_type_parameter._parameter_value == 'step5' %}
        ${step4_employee_agreement_sent_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week' and cohort_value_type_parameter._parameter_value == 'step5' %}
        ${step4_employee_agreement_sent_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' and cohort_value_type_parameter._parameter_value == 'step5' %}
        ${step4_employee_agreement_sent_timestamp_date}

      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month' and cohort_value_type_parameter._parameter_value == 'step6' %}
        ${step5_employee_agreement_signed_by_employee_timestamp_month}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week' and cohort_value_type_parameter._parameter_value == 'step6' %}
        ${step5_employee_agreement_signed_by_employee_timestamp_week}
      {% elsif row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' and cohort_value_type_parameter._parameter_value == 'step6' %}
        ${step5_employee_agreement_signed_by_employee_timestamp_date}
      {% else %}
      NULL
      {% endif %} ;;
  }

  # TEMPORARY SOLUTION
  measure: time_from_date_to_now {
    type: number

    sql:
      case
        when ('{% parameter column_dimension_parameter %}' = 'months_since_onboarding_created' or '{% parameter column_dimension_parameter %}' = 'months_since_previous_step')
        and ('{% parameter row_dimension_parameter %}' = 'onboarding_created_month' or '{% parameter row_dimension_parameter %}' = 'previous_onboarding_step_completion_month') then
          max(datediff('month', to_date(${dynamic_date}, 'yyyy-mm'), current_date()))

        when ('{% parameter column_dimension_parameter %}' = 'weeks_since_onboarding_created' or '{% parameter column_dimension_parameter %}' = 'weeks_since_previous_step')
        and ('{% parameter row_dimension_parameter %}' = 'onboarding_created_week' or '{% parameter row_dimension_parameter %}' = 'previous_onboarding_step_completion_week') then
          max(datediff('week', to_date(${dynamic_date}, 'yyyy-mm-dd'), current_date()))

        when ('{% parameter column_dimension_parameter %}' = 'months_since_onboarding_created' or '{% parameter column_dimension_parameter %}' = 'months_since_previous_step')
        and ('{% parameter row_dimension_parameter %}' = 'onboarding_created_week' or '{% parameter row_dimension_parameter %}' = 'previous_onboarding_step_completion_week') then
          max(datediff('month', to_date(${dynamic_date}, 'yyyy-mm-dd'), current_date()))

        when ('{% parameter column_dimension_parameter %}' = 'weeks_since_onboarding_created' or '{% parameter column_dimension_parameter %}' = 'weeks_since_previous_step')
        and ('{% parameter row_dimension_parameter %}' = 'onboarding_created_month' or '{% parameter row_dimension_parameter %}' = 'previous_onboarding_step_completion_month') then
          max(datediff('week', to_date(${dynamic_date}, 'yyyy-mm'), current_date()))

        when ('{% parameter column_dimension_parameter %}' = 'days_since_onboarding_created' or '{% parameter column_dimension_parameter %}' = 'days_since_previous_step')
        and ('{% parameter row_dimension_parameter %}' = 'onboarding_created_month' or '{% parameter row_dimension_parameter %}' = 'previous_onboarding_step_completion_month') then
          max(datediff('day', to_date(${dynamic_date}, 'yyyy-mm'), current_date()))

        when ('{% parameter column_dimension_parameter %}' = 'days_since_onboarding_created' or '{% parameter column_dimension_parameter %}' = 'days_since_previous_step')
        and ('{% parameter row_dimension_parameter %}' = 'onboarding_created_week' or '{% parameter row_dimension_parameter %}' = 'previous_onboarding_step_completion_week') then
          max(datediff('day', to_date(${dynamic_date}, 'yyyy-mm-dd'), current_date()))

        else
          max(datediff('day', to_date(${step0_client_signed_sow_timestamp_date}, 'yyyy-mm-dd'), current_date()))
      end
      ;;
  }
  # OLD MEASURE TO BE FIXED
  # measure: time_from_date_to_now {
  #   type: number

  #   sql:
  #     {% if ((column_dimension_parameter._parameter_value == 'months_since_onboarding_created' or column_dimension_parameter._parameter_value == 'months_since_previous_step')
  #       and (row_dimension_parameter._parameter_value == 'onboarding_created_month' or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month')) %}
  #       max(datediff('month', to_date(${dynamic_date}, 'yyyy-mm'), current_date()))

  #     {% elsif (column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' or column_dimension_parameter._parameter_value == 'weeks_since_previous_step')
  #     and (row_dimension_parameter._parameter_value == 'onboarding_created_week' or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week') %}
  #     max(datediff('week', to_date(${dynamic_date}, 'yyyy-mm-dd'), current_date()))

  #     {% elsif (column_dimension_parameter._parameter_value == 'months_since_onboarding_created' or column_dimension_parameter._parameter_value == 'months_since_previous_step')
  #     and (row_dimension_parameter._parameter_value == 'onboarding_created_week' or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week') %}
  #     max(datediff('month', to_date(${dynamic_date}, 'yyyy-mm-dd'), current_date()))

  #     {% elsif (column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' or column_dimension_parameter._parameter_value == 'weeks_since_previous_step')
  #     and (row_dimension_parameter._parameter_value == 'onboarding_created_month' or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month') %}
  #     max(datediff('week', to_date(${dynamic_date}, 'yyyy-mm'), current_date()))

  #     {% elsif (column_dimension_parameter._parameter_value == 'days_since_onboarding_created' or column_dimension_parameter._parameter_value == 'days_since_previous_step')
  #     and (row_dimension_parameter._parameter_value == 'onboarding_created_month' or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month') %}
  #     max(datediff('day', to_date(${dynamic_date}, 'yyyy-mm'), current_date()))

  #     {% elsif (column_dimension_parameter._parameter_value == 'days_since_onboarding_created' or column_dimension_parameter._parameter_value == 'days_since_previous_step')
  #     and (row_dimension_parameter._parameter_value == 'onboarding_created_week' or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week') %}
  #     max(datediff('day', to_date(${dynamic_date}, 'yyyy-mm-dd'), current_date()))

  #     {% else %}
  #     max(datediff('day', to_date(${step0_client_signed_sow_timestamp_date}, 'yyyy-mm-dd'), current_date()))
  #     {% endif %} ;;
  # }

  dimension: column_dimension {
    type: string
    sql:
      {% if cohort_value_type_parameter._parameter_value == 'step1' and column_dimension_parameter._parameter_value == 'months_since_onboarding_created' %}
        ${step1_months_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step1' and column_dimension_parameter._parameter_value == 'months_since_previous_step' %}
        ${step1_months_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step1' and column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' %}
        ${step1_weeks_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step1' and column_dimension_parameter._parameter_value == 'weeks_since_previous_step' %}
        ${step1_weeks_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step1' and column_dimension_parameter._parameter_value == 'days_since_onboarding_created' %}
        ${step1_days_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step1' and column_dimension_parameter._parameter_value == 'days_since_previous_step' %}
        ${step1_days_to_completed_since_previous_step}

      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and column_dimension_parameter._parameter_value == 'months_since_onboarding_created' %}
        ${step2_months_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and column_dimension_parameter._parameter_value == 'months_since_previous_step' %}
        ${step2_months_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' %}
        ${step2_weeks_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and column_dimension_parameter._parameter_value == 'weeks_since_previous_step' %}
        ${step2_weeks_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and column_dimension_parameter._parameter_value == 'days_since_onboarding_created' %}
        ${step2_days_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and column_dimension_parameter._parameter_value == 'days_since_previous_step' %}
        ${step2_days_to_completed_since_previous_step}

      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and column_dimension_parameter._parameter_value == 'months_since_onboarding_created' %}
        ${step3_months_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and column_dimension_parameter._parameter_value == 'months_since_previous_step' %}
        ${step3_months_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' %}
        ${step3_weeks_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and column_dimension_parameter._parameter_value == 'weeks_since_previous_step' %}
        ${step3_weeks_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and column_dimension_parameter._parameter_value == 'days_since_onboarding_created' %}
        ${step3_days_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and column_dimension_parameter._parameter_value == 'days_since_previous_step' %}
        ${step3_days_to_completed_since_previous_step}

      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and column_dimension_parameter._parameter_value == 'months_since_onboarding_created' %}
        ${step4_months_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and column_dimension_parameter._parameter_value == 'months_since_previous_step' %}
        ${step4_months_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' %}
        ${step4_weeks_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and column_dimension_parameter._parameter_value == 'weeks_since_previous_step' %}
        ${step4_weeks_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and column_dimension_parameter._parameter_value == 'days_since_onboarding_created' %}
        ${step4_days_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and column_dimension_parameter._parameter_value == 'days_since_previous_step' %}
        ${step4_days_to_completed_since_previous_step}

      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and column_dimension_parameter._parameter_value == 'months_since_onboarding_created' %}
        ${step5_months_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and column_dimension_parameter._parameter_value == 'months_since_previous_step' %}
        ${step5_months_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' %}
        ${step5_weeks_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and column_dimension_parameter._parameter_value == 'weeks_since_previous_step' %}
        ${step5_weeks_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and column_dimension_parameter._parameter_value == 'days_since_onboarding_created' %}
        ${step5_days_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and column_dimension_parameter._parameter_value == 'days_since_previous_step' %}
        ${step5_days_to_completed_since_previous_step}

      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and column_dimension_parameter._parameter_value == 'months_since_onboarding_created' %}
        ${step6_months_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and column_dimension_parameter._parameter_value == 'months_since_previous_step' %}
        ${step6_months_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and column_dimension_parameter._parameter_value == 'weeks_since_onboarding_created' %}
        ${step6_weeks_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and column_dimension_parameter._parameter_value == 'weeks_since_previous_step' %}
        ${step6_weeks_to_completed_since_previous_step}
      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and column_dimension_parameter._parameter_value == 'days_since_onboarding_created' %}
        ${step6_days_to_completed_since_onboarding_created}
      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and column_dimension_parameter._parameter_value == 'days_since_previous_step' %}
        ${step6_days_to_completed_since_previous_step}

      {% endif %} ;;
  }

  dimension: row_dimension {
    type: string
    sql:
      {% if row_dimension_parameter._parameter_value == 'onboarding_created_month'
        or row_dimension_parameter._parameter_value == 'onboarding_created_week'
        or row_dimension_parameter._parameter_value == 'onboarding_created_day'
        or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_month'
        or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_week'
        or row_dimension_parameter._parameter_value == 'previous_onboarding_step_completion_day' %}
        ${dynamic_date}

      {% elsif row_dimension_parameter._parameter_value == 'employment_country' %}
        ${country.country}
      {% elsif row_dimension_parameter._parameter_value == 'employment_region' %}
        ${country.deel_region}
      {% elsif row_dimension_parameter._parameter_value == 'organization' %}
        ${organization.company_name}
      {% elsif row_dimension_parameter._parameter_value == 'account_csm_segment' %}
        ${organization.account_csm_segment}
      {% else %}
        NULL
      {% endif %} ;;
  }

  measure: cohort_value_type {
    type: number
    sql:
      {% if denominator_parameter._parameter_value == 'all_onboardings' %}
        ${count}
      {% elsif cohort_value_type_parameter._parameter_value == 'step1' and denominator_parameter._parameter_value == 'previous_step_completed' %}
        ${count}
      {% elsif cohort_value_type_parameter._parameter_value == 'step2' and denominator_parameter._parameter_value == 'previous_step_completed' %}
        ${count_step_1_completed}
      {% elsif cohort_value_type_parameter._parameter_value == 'step3' and denominator_parameter._parameter_value == 'previous_step_completed' %}
        ${count_step_2_completed}
      {% elsif cohort_value_type_parameter._parameter_value == 'step4' and denominator_parameter._parameter_value == 'previous_step_completed' %}
        ${count_step_3_completed}
      {% elsif cohort_value_type_parameter._parameter_value == 'step5' and denominator_parameter._parameter_value == 'previous_step_completed' %}
        ${count_step_4_completed}
      {% elsif cohort_value_type_parameter._parameter_value == 'step6' and denominator_parameter._parameter_value == 'previous_step_completed' %}
        ${count_step_5_completed}
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [detail*]
    link: {label: "Country Aggregation"  url: "{{ agg_country._link }}"}
    link: {label: "Region Aggregation"  url: "{{ agg_region._link }}"}
    link: {label: "Organization Aggregation"  url: "{{ agg_organization._link }}"}
    link: {label: "CSM Tier Aggregation"  url: "{{ agg_account_csm_segment._link }}"}
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Dimensions
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------


  dimension: onboarding_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ONBOARDING_ID" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: has_bank_details_submitted {
    type: yesno
    sql: ${TABLE}."HAS_BANK_DETAILS_SUBMITTED" ;;
  }

  dimension: has_deposit_paid {
    type: yesno
    sql: ${TABLE}."HAS_DEPOSIT_PAID" ;;
  }

  dimension: is_cancelled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."IS_CANCELLED" ;;
  }

  dimension: is_completed {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."IS_COMPLETED" ;;
  }

  dimension: last_completed_funnel_step {
    type: string
    sql: ${TABLE}."LAST_COMPLETED_FUNNEL_STEP" ;;
  }

  dimension: cancellation_step {
    type: string
    sql: ${TABLE}."CANCELLATION_STEP" ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - cancelled
# ------------------------------------------------------------------------------------------

  dimension_group: cancelled_timestamp {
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
    sql: CAST(${TABLE}."CANCELLED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: hours_to_cancelled_since_onboarding_created {
    type: number
    group_label: "Cancellation - processing times"
    sql: ${TABLE}."HOURS_TO_CANCELLED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: days_to_cancelled_since_onboarding_created {
    type: number
    group_label: "Cancellation - processing times"
    sql: ${TABLE}."DAYS_TO_CANCELLED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: weeks_to_cancelled_since_onboarding_created {
    type: number
    group_label: "Cancellation - processing times"
    sql: ${TABLE}."WEEKS_TO_CANCELLED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: months_to_cancelled_since_onboarding_created {
    type: number
    group_label: "Cancellation - processing times"
    sql: ${TABLE}."MONTHS_TO_CANCELLED_SINCE_ONBOARDING_CREATED" ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - step 0
# ------------------------------------------------------------------------------------------

  dimension_group: step0_client_signed_sow_timestamp {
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
    sql: CAST(${TABLE}."STEP0_CLIENT_SIGNED_SOW_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step0_has_client_signed_sow {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP0_HAS_CLIENT_SIGNED_SOW" ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - step 1
# ------------------------------------------------------------------------------------------

  dimension_group: step1_employee_clicked_activation_link_timestamp {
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
    sql: CAST(${TABLE}."STEP1_EMPLOYEE_CLICKED_ACTIVATION_LINK_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step1_has_employee_clicked_activation_link {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP1_HAS_EMPLOYEE_CLICKED_ACTIVATION_LINK" ;;
  }

  dimension: step1_hours_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: ${TABLE}."STEP1_HOURS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: step1_hours_to_completed_since_previous_step {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: ${TABLE}."STEP1_HOURS_TO_COMPLETED_SINCE_PREVIOUS_STEP" ;;
  }

  dimension: step1_days_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: case
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step1_days_to_completed_since_previous_step {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: case
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP1_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step1_weeks_to_completed_since_onboarding_created {
    type: string
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: case
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step1_weeks_to_completed_since_previous_step {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: case
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP1_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step1_months_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: case
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step1_months_to_completed_since_previous_step {
    type: number
    group_label: "Step 1 - employee clicked activation link - processing times"
    sql: case
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP1_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - step 2
# ------------------------------------------------------------------------------------------

  dimension_group: step2_additional_details_provided_timestamp {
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
    sql: CAST(${TABLE}."STEP2_ADDITIONAL_DETAILS_PROVIDED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }



  dimension: step2_has_additional_details_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP2_HAS_ADDITIONAL_DETAILS_PROVIDED" ;;
  }

  dimension: step2_hours_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: ${TABLE}."STEP2_HOURS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: step2_hours_to_completed_since_previous_step {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: ${TABLE}."STEP2_HOURS_TO_COMPLETED_SINCE_PREVIOUS_STEP" ;;
  }

  dimension: step2_days_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: case
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step2_days_to_completed_since_previous_step {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: case
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP2_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step2_weeks_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: case
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step2_weeks_to_completed_since_previous_step {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: case
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP2_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step2_months_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: case
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step2_months_to_completed_since_previous_step {
    type: number
    group_label: "Step 2 - additional details provided - processing times"
    sql: case
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP2_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - step 3
# ------------------------------------------------------------------------------------------

  dimension_group: step3_additional_details_approved_timestamp {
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
    sql: CAST(${TABLE}."STEP3_ADDITIONAL_DETAILS_APPROVED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step3b_has_compliance_docs_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP3B_HAS_COMPLIANCE_DOCS_PROVIDED" ;;
  }

  dimension: step3c_has_work_eligibility_details_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP3C_HAS_WORK_ELIGIBILITY_DETAILS_PROVIDED" ;;
  }

  dimension: step3d_has_payroll_and_compliance_details_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP3D_HAS_PAYROLL_AND_COMPLIANCE_DETAILS_PROVIDED" ;;
  }

  dimension: step3_has_additional_details_approved {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP3_HAS_ADDITIONAL_DETAILS_APPROVED" ;;
  }

  dimension: step3_hours_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: ${TABLE}."STEP3_HOURS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: step3_hours_to_completed_since_previous_step {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: ${TABLE}."STEP3_HOURS_TO_COMPLETED_SINCE_PREVIOUS_STEP" ;;
  }

  dimension: step3_days_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: case
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step3_days_to_completed_since_previous_step {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: case
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP3_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
    end ;;
  }

  dimension: step3_weeks_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: case
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step3_weeks_to_completed_since_previous_step {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: case
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP3_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step3_months_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: case
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step3_months_to_completed_since_previous_step {
    type: number
    group_label: "Step 3 - additional details approved - processing times"
    sql: case
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP3_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - step 4
# ------------------------------------------------------------------------------------------

  dimension_group: step4_employee_agreement_sent_timestamp {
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
    sql: CAST(${TABLE}."STEP4_EMPLOYEE_AGREEMENT_SENT_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step4_is_employee_agreement_sent {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP4_IS_EMPLOYEE_AGREEMENT_SENT" ;;
  }

  dimension: step4_hours_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 4 - EA sent - processing times"
    sql: ${TABLE}."STEP4_HOURS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: step4_hours_to_completed_since_previous_step {
    type: number
    group_label: "Step 4 - EA sent - processing times"
    sql: ${TABLE}."STEP4_HOURS_TO_COMPLETED_SINCE_PREVIOUS_STEP" ;;
  }

  dimension: step4_days_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 4 - employee agreement sent - processing times"
    sql: case
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step4_days_to_completed_since_previous_step {
    type: number
    group_label: "Step 4 - employee agreement sent - processing times"
    sql: case
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP4_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step4_weeks_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 4 - EA sent - processing times"
    sql: case
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step4_weeks_to_completed_since_previous_step {
    type: number
    group_label: "Step 4 - EA sent - processing times"
    sql: case
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP4_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step4_months_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 4 - EA sent - processing times"
    sql: case
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step4_months_to_completed_since_previous_step {
    type: number
    group_label: "Step 4 - EA sent - processing times"
    sql: case
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP4_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }


# ------------------------------------------------------------------------------------------
# Dimensions - step 5
# ------------------------------------------------------------------------------------------

  dimension_group: step5_employee_agreement_signed_by_employee_timestamp {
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
    sql: CAST(${TABLE}."STEP5_EMPLOYEE_AGREEMENT_SIGNED_BY_EMPLOYEE_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step5_is_employee_agreement_signed_by_employee {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP5_IS_EMPLOYEE_AGREEMENT_SIGNED_BY_EMPLOYEE" ;;
  }

  dimension: step5_hours_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: ${TABLE}."STEP5_HOURS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: step5_hours_to_completed_since_previous_step {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: ${TABLE}."STEP5_HOURS_TO_COMPLETED_SINCE_PREVIOUS_STEP" ;;
  }

  dimension: step5_days_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: case
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step5_days_to_completed_since_previous_step {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: case
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP5_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step5_weeks_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: case
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step5_weeks_to_completed_since_previous_step {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: case
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP5_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step5_months_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: case
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step5_months_to_completed_since_previous_step {
    type: number
    group_label: "Step 5 - EA signed by employee - processing times"
    sql: case
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP5_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

# ------------------------------------------------------------------------------------------
# Dimensions - step 6
# ------------------------------------------------------------------------------------------

  dimension_group: step6_employee_agreement_countersigned_by_deel_timestamp {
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
    sql: CAST(${TABLE}."STEP6_EMPLOYEE_AGREEMENT_COUNTERSIGNED_BY_DEEL_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step6_is_employee_agreement_countersigned_by_deel {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."STEP6_IS_EMPLOYEE_AGREEMENT_COUNTERSIGNED_BY_DEEL" ;;
  }

  dimension: step6_hours_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: ${TABLE}."STEP6_HOURS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" ;;
  }

  dimension: step6_hours_to_completed_since_previous_step {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: ${TABLE}."STEP6_HOURS_TO_COMPLETED_SINCE_PREVIOUS_STEP" ;;
  }

  dimension: step6_days_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: case
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step6_days_to_completed_since_previous_step {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: case
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP6_DAYS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step6_weeks_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: case
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step6_weeks_to_completed_since_previous_step {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: case
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP6_WEEKS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }

  dimension: step6_months_to_completed_since_onboarding_created {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: case
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" < 10 then '0' || ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED" >= 12 then '12+'
            else ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_ONBOARDING_CREATED"::text
        end ;;
  }

  dimension: step6_months_to_completed_since_previous_step {
    type: number
    group_label: "Step 6 - EA countersigned by Deel - processing times"
    sql: case
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'Yes' then 'Cancelled'
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" is null and ${is_cancelled} = 'No' then 'Onboarding in-progress'
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" < 10 then '0' || ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
            when ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP" >= 12 then '12+'
            else ${TABLE}."STEP6_MONTHS_TO_COMPLETED_SINCE_PREVIOUS_STEP"::text
        end ;;
  }



# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Measures
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------


  measure: count_distinct_months {
    description: "Count of unique months."
    type: count_distinct
    sql: ${step0_client_signed_sow_timestamp_month} ;;
  }

  measure: count {
    label: "Count step 0 - SOW signed / Email sent to employee"
    type: count
    drill_fields: [detail*]
    link: {label: "Country Aggregation"  url: "{{ agg_country._link }}"}
    link: {label: "Region Aggregation"  url: "{{ agg_region._link }}"}
    link: {label: "Organization Aggregation"  url: "{{ agg_organization._link }}"}
    link: {label: "CSM Tier Aggregation"  url: "{{ agg_account_csm_segment._link }}"}
  }

  measure: count_cancelled {
    type: count
    filters: [is_cancelled: "Yes"]
    drill_fields: [detail*]
  }

  measure: pct_cancelled {
    type: number
    sql: ${count_cancelled} / nullif(${count}, 0) ;;
    value_format_name: percent_0
    drill_fields: [detail*]
  }

  measure: count_completed {
    type: count
    filters: [is_completed: "Yes"]
    drill_fields: [detail*]
  }

  measure: pct_completed {
    type: number
    sql: ${count_completed} / nullif(${count}, 0) ;;
    value_format_name: percent_0
    drill_fields: [detail*]
  }

  measure: count_during_onboarding {
    type: count
    filters: [is_completed: "No"]
    drill_fields: [detail*]
  }

  measure: pct_during_onboarding {
    type: number
    sql: ${count_during_onboarding} / nullif(${count}, 0) ;;
    value_format_name: percent_0
    drill_fields: [detail*]
  }

  measure: count_total {
    label: "Count step 0 - SOW signed / Email sent to employee"
    group_label: "Funnel measures"
    type: count
    drill_fields: [detail*]
  }

  measure: count_step_1_completed {
    label: "Count step 1 - Activation link clicked"
    group_label: "Funnel measures"
    type: count
    filters: [step1_has_employee_clicked_activation_link: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_step_2_completed {
    label: "Count step 2 - Additional details provided"
    group_label: "Funnel measures"
    type: count
    filters: [step2_has_additional_details_provided: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_step_3_completed {
    label: "Count step 3 - Additional details approved"
    group_label: "Funnel measures"
    type: count
    filters: [step3_has_additional_details_approved: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_step_4_completed {
    label: "Count step 4 - EA sent"
    group_label: "Funnel measures"
    type: count
    filters: [step4_is_employee_agreement_sent: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_step_5_completed {
    label: "Count step 5 - EA signed by employee"
    group_label: "Funnel measures"
    type: count
    filters: [step5_is_employee_agreement_signed_by_employee: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_step_6_completed {
    label: "Count step 6 - EA countersigned"
    group_label: "Funnel measures"
    type: count
    filters: [step6_is_employee_agreement_countersigned_by_deel: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_cancelled_on_step_1 {
    label: "Count cancelled on step 1 - activation link not clicked"
    group_label: "Funnel measures - cancellations"
    type: count
    filters: [cancellation_step: "Step 1 - activation link not clicked"]
    drill_fields: [detail*]
  }

  measure: count_cancelled_on_step_2 {
    label: "Count cancelled on step 2 - additional details missing"
    group_label: "Funnel measures - cancellations"
    type: count
    filters: [cancellation_step: "Step 2 - EA additional details missing"]
    drill_fields: [detail*]
  }

  measure: count_cancelled_on_step_3 {
    label: "Count cancelled on step 3 - additional details not approved"
    group_label: "Funnel measures - cancellations"
    type: count
    filters: [cancellation_step: "Step 3 - EA additional details not approved"]
    drill_fields: [detail*]
  }

  measure: count_cancelled_on_step_4 {
    label: "Count cancelled on step 4 - EA not sent"
    group_label: "Funnel measures - cancellations"
    type: count
    filters: [cancellation_step: "Step 4 - EA not sent"]
    drill_fields: [detail*]
  }

  measure: count_cancelled_on_step_5 {
    label: "Count cancelled on step 5 - EA not signed by employee"
    group_label: "Funnel measures - cancellations"
    type: count
    filters: [cancellation_step: "Step 5 - EA not signed by employee"]
    drill_fields: [detail*]
  }

  measure: count_cancelled_on_step_6 {
    label: "Count cancelled on step 6 - EA not countersigned"
    group_label: "Funnel measures - cancellations"
    type: count
    filters: [cancellation_step: "Step 6 - EA not countersigned by Deel"]
    drill_fields: [detail*]
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Drill-down sets
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  set: detail {
    fields: [
      contract.admin_dash_link,
      eor_employee_onboarding_flows.employee_manager_link,
      eor_employee_onboarding_flows.onboarding_id,
      eor_contracts_base.employee_legal_name,
      country.country,
      country.deel_region,
      organization.company_name,
      organization.account_csm_segment,
      eor.eor_name,
      eor_contracts_base.start_date,
      eor_contracts_base.actual_start_date,
      is_completed,
      is_cancelled,
      cancellation_step,
      step0_client_signed_sow_timestamp_time,
      step1_employee_clicked_activation_link_timestamp_time,
      step2_additional_details_provided_timestamp_time,
      step3_additional_details_approved_timestamp_time,
      step4_employee_agreement_sent_timestamp_time,
      step5_employee_agreement_signed_by_employee_timestamp_time,
      step6_employee_agreement_countersigned_by_deel_timestamp_time
    ]
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Drill-down dummmy measures
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  measure: agg_country {
    drill_fields: [country.country, count]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: agg_region {
    drill_fields: [country.deel_region, count]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: agg_organization {
    drill_fields: [organization.company_name, count]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: agg_account_csm_segment {
    drill_fields: [organization.account_csm_segment, count]
    hidden:yes
    sql: 1=1 ;;
  }

}
