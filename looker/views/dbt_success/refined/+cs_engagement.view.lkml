include: "/looker/views/dbt_success/base/cs_engagement.view.lkml"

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
      cs_engagement.engagement_strength,
      cs_engagement.is_golden_organization,
      cs_engagement.total_golden_points,
      cs_engagement.total_points_to_golden,
      cs_engagement.saas_revenue_growth,
      cs_engagement.num_saas_primary_products_added,
      cs_engagement.has_order_form,
      cs_engagement.latest_order_form_end_date,
      cs_engagement.csm_engagement_framework_status,
      cs_engagement.csm_engagement_framework_status_end_last_quarter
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

  measure: total_clients {
    label: "# Clients"
    description: "Number of Clients. Can include active clients in the month and clients that were active in the end of last quarter."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [detail*]
  }

  measure: total_active_clients {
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
    label: "# Active Clients, excluding 'pooled scale' and non-onboarded"
    description: "Number of CS Active clients. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_active_clients_end_last_quarter {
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
    label: "# Active Clients End of Last Quarter, excluding 'pooled scale' and non-onboarded"
    description: ""
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    hidden:  yes
    filters: [was_included_in_portfolio_end_last_quarter : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_disengaged_clients {
    label: "# Disengaged Clients"
    description: "Number of Disengaged Clients. A disengaged client is a client that is active in the month, doesn't have a slack channel and hadn't any activity during it's segment's assigned engagement widow."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [is_disengaged : "yes", is_active_in_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_clients_with_order_form {
    label: "# Clients with Order Form"
    description: "Number of Clients under an active Order Form in admin."
    label_from_parameter: reporting_timeframe
    sql: ${organization_id};;
    filters: [has_order_form : "yes", is_active_in_month : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_disengaged_clients {
    label: "% Disengaged Clients"
    description: "% of Disengaged Clients"
    sql:${total_disengaged_clients} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: perc_clients_with_order_forms {
    label: "% Clients with Order Form"
    description: "% of of Clients under an active Order Form in admin."
    sql:${total_clients_with_order_form} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: csm_engagement_framework_score_sum {
    label: "Sum of CSM Engagement Portfolio Scores"
    description: "Sum of total engagement framework scores. Used for final score calculation"
    sql: ${csm_engagement_framework_score};;
    filters: [is_included_in_portfolio : "yes"]
    type: sum
    hidden: yes
    value_format_name: decimal_0
  }

  measure: target_baseline_csm_engagement_framework_score_sum {
    label: "Sum of Target CSM Engagement Portfolio Scores"
    description: "Sum of target engagement framework scores. Used for target score calculation"
    sql: ${target_baseline_csm_engagement_framework_score};;
    filters: [was_included_in_portfolio_end_last_quarter : "yes"]
    type: sum
    hidden: yes
    value_format_name: decimal_0
  }

  measure: csm_engagement_framework_score_final {
    label: "CSM Engagement Portfolio Score"
    description: "Final score for the CSM Engagement Framework on the client portfolio. Calculated by the weigthed average of client scores. 4 points if client has an Order Form, 3 points if its Golden and expanding, 2 if Goldenn but not expanding, 1 if it's engaged and 0 for disengaged clients."
    sql:${csm_engagement_framework_score_sum} / nullif(${total_active_clients_in_portfolio}, 0) ;;
    type: number
    value_format_name: decimal_3
    drill_fields: [detail*]
  }

  measure: csm_engagement_framework_score_target {
    label: "Target CSM Engagement Portfolio Score"
    description: "Target score for the CSM Engagement Framework on the client portfolio. Defined as 20% increase over Score on the last day of previous quarter."
    sql:
    case
      when ${target_baseline_csm_engagement_framework_score_sum}*1.2 / nullif(${total_active_clients_in_portfolio_end_last_quarter}, 0) > 4 then 4
      else ${target_baseline_csm_engagement_framework_score_sum}*1.2 / nullif(${total_active_clients_in_portfolio_end_last_quarter}, 0)
    end;;
    type: number
    value_format_name: decimal_3
    drill_fields: [detail*]
  }


#}

}
