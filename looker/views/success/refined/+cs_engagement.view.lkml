include: "../base/cs_engagement.view.lkml"

view: +cs_engagement {

##################
#---PARAMETERS---#
##################

#{

  parameter: reporting_timeframe {
    type: unquoted
    allowed_value: {
      label: "Daily"
      value: "date"
    }
    allowed_value: {
      label: "Weekly"
      value: "week"
    }
    allowed_value: {
      label: "Monthly"
      value: "month"
    }
    allowed_value: {
      label: "Quarterly"
      value: "quarter"
    }
    allowed_value: {
      label: "Yearly"
      value: "year"
    }
    default_value: "month"
    description: "Select the timeframe for reporting the metric"
  }

  parameter: csm_owner_at {
    type: unquoted
    allowed_value: {
      label: "Current"
      value: "current"
    }
    allowed_value: {
      label: "At Reporting Date"
      value: "at_date"
    }
    default_value: "current"
    description: "Select the time for CSM Owner assigned"
  }

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      dim_organization.admin_org_link,
      dim_organization.company_name,
      cs_engagement.csm_client_segment_at_date,
      dim_salesforce_user.name,
      cs_engagement.is_active_in_month,
      cs_engagement.is_onboarding_complete,
      cs_engagement.is_escalations_only,
      cs_engagement.engagement_strength,
      cs_engagement.is_golden_organization,
      cs_engagement.total_golden_points,
      cs_engagement.total_points_to_golden,
      cs_engagement.saas_revenue_growth,
      cs_engagement.num_saas_primary_products_added,
      cs_engagement.has_order_form,
      cs_engagement.latest_order_form_end_date,
      cs_engagement.csm_engagement_framework_status,
      cs_engagement.csm_engagement_framework_status_end_last_quarter,
      cs_engagement.csm_engagement_cadence_score_final
    ]
  }

  set: csm_detail {
    fields: [
      cs_engagement.reporting_date,
      dim_salesforce_user.manager_name,
      dim_salesforce_user.name,
      csm_engagement_framework_score_final,
      csm_engagement_framework_score_target
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  filter: is_active_timeframe {
    description: "Filter used to dynamically filter the source table to the selected timeframe in the parameter"
    hidden: yes
    type: yesno
    sql:
      {% if reporting_timeframe._parameter_value == 'year' %}
        ${is_year_last_day_or_now}
      {% elsif reporting_timeframe._parameter_value == 'quarter' %}
        ${is_quarter_last_day_or_now}
      {% elsif reporting_timeframe._parameter_value == 'month' %}
        ${is_month_last_day_or_now}
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        ${is_week_last_day_or_now}
      {% else %}
        1=1
      {% endif %}
      ;;
  }

  dimension: client_engagement_status {
    description: "The engagement status of the organization in the reporting date."
    type: string
    sql:
      case
        when ${client_engagement_status_raw} = 'disengaged' then '1. Disengaged'
        when ${client_engagement_status_raw} = 'low_engagement' then '2. Low Engagement'
        when ${client_engagement_status_raw} = 'high_engagement' then '3. High Engagement'
        when ${client_engagement_status_raw} = 'golden_flat' then '4. Golden Flat'
        when ${client_engagement_status_raw} = 'golden_growing' then '5. Golden Growing'
        when ${client_engagement_status_raw} = 'golden_expanding' then '6. Golden Expanding'
        when ${client_engagement_status_raw} = 'not_active' then '0. Not Active'
        else ${client_engagement_status_raw}
      end
    ;;
  }

  dimension: assigned_csm_owner_id {
    description: "CSM Owner ID at the selected assignment time from `CSM Owner At` parameter"
    hidden: yes
    type: string
    sql:
      {% if csm_owner_at._parameter_value == 'current' %}
        ${dim_organization.csm_id}
      {% elsif csm_owner_at._parameter_value == 'at_date' %}
        ${cs_engagement.account_csm_id}
      {% else %}
        ${dim_organization.csm_id}
      {% endif %}
      ;;
  }

  dimension: saas_revenue_growth {
    description: "Percentage of SaaS Revenue Growth when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
    type: number
    sql: ${saas_revenue_growth_in_window} ;;
    value_format_name: percent_1
  }

#}

##################
#----MEASURES----#
##################

#{

  ###---AUX METRICS---###
  measure: max_reporting_date {
    group_label: "AUX Metrics"
    label: "Max Reporting Date"
    description: "Max (latest) reporting date (used for calculations)"
    sql: ${reporting_date};;
    type: max
    hidden:  yes
  }

  ###---GENERAL METRICS---###
  measure: count_csms {
    group_label: "General Metrics"
    label: "Count CSMs"
    description: "Count of distinct CSMs on the Reporting Timeframe."
    sql: ${account_csm_id} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_clients {
    group_label: "General Metrics"
    label: "# Clients"
    description: "Number of Clients. Can include active clients in the month and clients that were active in the end of last quarter."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [detail*]
  }

  measure: total_active_clients {
    group_label: "General Metrics"
    label: "# Active Clients"
    description: "Number of CS Active clients. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [detail*]
  }

  measure: total_active_clients_in_portfolio {
    group_label: "General Metrics"
    label: "# Clients in Portfolio"
    description: "Number of CS Active clients that have completed their onboarding (and are not assigned to the 'Scaled Pooled' segment, if the reporting date is before '2025-01-01'). A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_active_clients_end_last_quarter {
    group_label: "General Metrics"
    label: "# Active Clients End of Last Quarter"
    description: ""
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    hidden:  yes
    filters: [was_active_end_last_quarter : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_active_clients_in_portfolio_end_last_quarter {
    group_label: "General Metrics"
    label: "# Clients in Portfolio End of Last Quarter"
    description: ""
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    hidden:  yes
    filters: [was_included_in_portfolio_end_last_quarter : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_active_clients_senior_csm {
    group_label: "General Metrics"
    label: "# Active Clients with 'Senior CSM' target (2.75)"
    description: "Number of CS Active clients assigned to a CSM that was Senior-level (or higher) at the end of the previous quarter. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", engagement_score_target_level: "senior_csm"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_in_portfolio_senior_csm {
    group_label: "General Metrics"
    label: "# Active Clients with 'Senior CSM' target (2.75)"
    description: "Number of CS Active clients assigned to a CSM that was Senior-level (or higher) at the end of the previous quarter. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month. Clients that haven't completed their onboarding or whose journey is 'Escalations Only' are excluded."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes", engagement_score_target_level: "senior_csm"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_csm {
    group_label: "General Metrics"
    label: "# Active Clients with 'CSM' target (2.50)"
    description: "Number of CS Active clients assigned to a CSM that was not Associate-level or Senior-level (or higher) at the end of the previous quarter. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", engagement_score_target_level: "csm"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_in_portfolio_csm {
    group_label: "General Metrics"
    label: "# Active Clients with 'CSM' target (2.50)"
    description: "Number of CS Active clients assigned to a CSM that was not Associate-level or Senior-level (or higher) at the end of the previous quarter. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month. Clients that haven't completed their onboarding or whose journey is 'Escalations Only are excluded."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes", engagement_score_target_level: "csm"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_associate_csm {
    group_label: "General Metrics"
    label: "# Active Clients with 'Associate CSM' target (1.85)"
    description: "Number of CS Active clients assigned to a CSM that was Associate-level at the end of the previous quarter. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", engagement_score_target_level: "associate_csm"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_in_portfolio_associate_csm {
    group_label: "General Metrics"
    label: "# Active Clients with 'Associate CSM' target (1.85)"
    description: "Number of CS Active clients assigned to a CSM that was Associate-level at the end of the previous quarter. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month. Clients that haven't completed their onboarding or whose journey is 'Escalations Only are excluded."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes", engagement_score_target_level: "associate_csm"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_scaled_pooled {
    group_label: "General Metrics"
    label: "# Active Clients with 'Scaled Pooled' target"
    description: "Number of CS Active clients to the 'Scaled Pooled' CSM. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", engagement_score_target_level: "scaled_pooled"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_in_portfolio_scaled_pooled {
    group_label: "General Metrics"
    label: "# Active Clients with 'Scaled Pooled' target"
    description: "Number of CS Active clients assigned to the 'Scaled Pooled' CSM. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month. Clients that haven't completed their onboarding or whose journey is 'Escalations Only' are excluded."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes", engagement_score_target_level: "scaled_pooled"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  ###---CS METRICS---###
  measure: total_disengaged_clients {
    group_label: "CS Metrics"
    label: "# Disengaged Clients"
    description: "Number of Disengaged Clients, as per the Engagement Framework"
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [csm_engagement_framework_status : "1. Disengaged", is_active_in_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_disengaged_clients {
    group_label: "CS Metrics"
    label: "% Disengaged Clients"
    description: "% of Disengaged Clients"
    sql:${total_disengaged_clients} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: count_golden_organizations {
    group_label: "CS Metrics"
    label: "Count Golden Organizations"
    description: "Number of active organizations that are Golden."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_golden_organization : "yes", is_active_in_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_golden_organizations {
    group_label: "CS Metrics"
    label: "% Golden Organizations"
    description: "% of active organizations that are Golden."
    sql:${count_golden_organizations} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: total_clients_with_order_form {
    group_label: "CS Metrics"
    label: "# Clients with Order Form"
    description: "Number of Clients under an active Order Form in admin."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [has_order_form : "yes", is_active_in_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_clients_with_order_forms {
    group_label: "CS Metrics"
    label: "% Clients with Order Form"
    description: "% of of Clients under an active Order Form in admin."
    sql:${total_clients_with_order_form} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: csm_engagement_framework_score_sum {
    group_label: "CS Metrics"
    label: "Sum of CSM Engagement Portfolio Scores"
    description: "Sum of total engagement framework scores. Used for final score calculation"
    sql: ${csm_engagement_framework_score};;
    filters: [is_active_in_month: "yes"]
    type: sum
    hidden: yes
    value_format_name: decimal_0
  }

  measure: target_baseline_csm_engagement_framework_score_sum {
    group_label: "CS Metrics"
    label: "Sum of Target CSM Engagement Portfolio Scores"
    description: "Sum of target engagement framework scores. Used for target score calculation"
    sql: ${target_baseline_csm_engagement_framework_score};;
    filters: [was_active_end_last_quarter: "yes"]
    type: sum
    hidden: yes
    value_format_name: decimal_0
  }

  measure: target_baseline_csm_engagement_framework_score_sum_scaled_pooled {
    group_label: "CS Metrics"
    label: "Sum of Target CSM Engagement Portfolio Scores"
    description: "Sum of target engagement framework scores. Used for target score calculation"
    sql: ${target_baseline_csm_engagement_framework_score};;
    filters: [was_active_end_last_quarter: "yes", was_csm_scaled_pooled_end_last_quarter: "yes", engagement_score_target_level: "scaled_pooled"]
    type: sum
    hidden: yes
    value_format_name: decimal_0
  }

  measure: csm_engagement_cadence_score_final {
    group_label: "CS Metrics"
    label: "CSM Engagement Cadence Score"
    type: average
    sql: ${TABLE}.csm_engagement_cadence_score ;;
    description: "Assesses the engagement cadence between the CSM and the client, based on the recommended cadence windows per revenue-based client segment (L1: 14 days, L2: 30 days, L3 / Scale: 90 days). Points (0 - 4) are attributed as follows:
    * 0 points: Client has no activity ever OR Client's last activity has more than 100% delay (2 * cadence window) and is of low-engagement type
    * 1 point: Client's last activity has more than 100% delay (2 * cadence window) and is of high-engagement type OR Client's last activity has less than 100% delay (2 * cadence window) and is of low-engagement type
    * 2 points: Client's last activity has 50% - 100% delay (1.5 * cadence window - 2 * cadence window) and is of high-engagement type
    * 3 points: Client's last activity has 0% - 50% delay (0 * cadence window - 1.5 * cadence window) and is of high-engagement type
    * 4 points: Client's last activity has no delay (<= 1 * cadence window) and is of high-engagement type"
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: total_active_clients_scaled_pooled_end_last_quarter {
    group_label: "CS Metrics"
    label: "# Active Clients with 'Scaled Pooled' target"
    description: "Number of CS Active clients assigned to 'Scaled Pooled' or 'CSM Team' CSM at reporting date. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [was_active_end_last_quarter: "yes", was_csm_scaled_pooled_end_last_quarter: "yes", engagement_score_target_level: "scaled_pooled"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: total_active_clients_in_portfolio_scaled_pooled_end_last_quarter {
    group_label: "CS Metrics"
    label: "# Active Clients with 'Scaled Pooled' target"
    description: "Number of CS Active clients assigned to 'Scaled Pooled' or 'CSM Team' CSM at reporting date. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month. Clients that haven't completed their onboarding are excluded."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [was_active_end_last_quarter: "yes", was_csm_scaled_pooled_end_last_quarter: "yes", engagement_score_target_level: "scaled_pooled"]
    type: count_distinct
    hidden: yes
    value_format_name: decimal_0
  }

  measure: target_baseline_csm_engagement_framework_score_avg_scaled_pool {
    group_label: "CS Metrics"
    label: "Avg of Target Baseline CSM Engagement Portfolio Scores (Scaled Pooled)"
    description: "Avg of target baseline engagement framework scores (baseline is calculated at the end of the previous quarter), calculated only for clients assigned to 'Scaled Pooled' or 'CSM Team' csm. Used for target score calculation"
    sql:
    coalesce(
      ${target_baseline_csm_engagement_framework_score_sum_scaled_pooled}
      /
      nullif(
        ${total_active_clients_in_portfolio_scaled_pooled_end_last_quarter}
      , 0)
    ,0)
    ;;
    type: number
    hidden: yes
    value_format_name: decimal_0
  }

  measure: csm_engagement_framework_score_final {
    group_label: "CS Metrics"
    label: "CSM Engagement Portfolio Score"
    description: "Final score for the CSM Engagement Framework on the client portfolio. Calculated by the weighted average of client scores. 4 points if client has an Order Form, 3 points if Golden and expanding, 2 if Golden but not expanding, 1 if engaged but not Golden and 0 if disengaged."
    sql:${csm_engagement_framework_score_sum} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: decimal_3
    drill_fields: [detail*]
  }

  measure: csm_engagement_framework_score_target {
    group_label: "CS Metrics"
    label: "Target CSM Engagement Portfolio Score"
    description: "Target score for the CSM Engagement Framework on the client portfolio. BEFORE Q1'2025: Defined as 20% increase over Score on the last day of previous quarter; ON/AFTER Q1'2025: Fixed targets depending on CSM Seniority (and 30% increase over Score on the last day of the previous quarter for Scaled Pooled)."
    sql:
    case
      when ${max_reporting_date} < '2025-01-01' then
        case
          when
            ${target_baseline_csm_engagement_framework_score_sum} * 1.20
            /
            nullif(
              ${total_active_clients_end_last_quarter}
            , 0)
            > 4 then 4
          else
            ${target_baseline_csm_engagement_framework_score_sum} * 1.20
            /
            nullif(
              ${total_active_clients_end_last_quarter}
            , 0)
        end
      when ${max_reporting_date} >= '2025-01-01' then
        case
          when
            (
              ${total_active_clients_scaled_pooled_end_last_quarter} * 1.30 *            ${target_baseline_csm_engagement_framework_score_avg_scaled_pool}
              + ${total_active_clients_senior_csm} * 2.75
              + ${total_active_clients_csm} * 2.50
              + ${total_active_clients_associate_csm} * 1.85
            )
            /
            nullif(
              ${total_active_clients_scaled_pooled_end_last_quarter}
              + ${total_active_clients_senior_csm}
              + ${total_active_clients_csm}
              + ${total_active_clients_associate_csm}
            , 0)
            > 4 then 4
            else
            (
              ${total_active_clients_scaled_pooled_end_last_quarter} * 1.30 *           ${target_baseline_csm_engagement_framework_score_avg_scaled_pool}
              + ${total_active_clients_senior_csm} * 2.75
              + ${total_active_clients_csm} * 2.50
              + ${total_active_clients_associate_csm} * 1.85
            )
            /
            nullif(
              ${total_active_clients_scaled_pooled_end_last_quarter}
              + ${total_active_clients_senior_csm}
              + ${total_active_clients_csm}
              + ${total_active_clients_associate_csm}
            , 0)
        end
    end
    ;;
    ## Prevent target from being displayed if 'Scaled Pooled' or 'CSM Team' are included in the target (doesn't affect the Scaled Pooled Target Score tile)
    html:
      {% if total_active_clients_scaled_pooled_end_last_quarter._value > 0 %}
        <p style="color: white; background-color: white;">{{ value }}</p>
      {% else %}
        <p style="color: black;">{{ value }}</p>
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_3
    drill_fields: [detail*]
  }

#}

}
