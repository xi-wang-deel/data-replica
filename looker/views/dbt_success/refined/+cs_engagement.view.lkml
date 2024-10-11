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
      cs_engagement.csm_engagement_framework_status,
      cs_engagement.csm_engagement_framework_score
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

#}

##################
#----MEASURES----#
##################

#{

  measure: total_active_clients {
    label: "# Active Clients"
    description: "Number of CS Active clients. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    label_from_parameter: reporting_timeframe
    sql:
      {% if reporting_timeframe._parameter_value == 'year' %}
        iff(${is_year_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'quarter' %}
        iff(${is_quarter_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'month' %}
        iff(${is_month_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_week_last_day_or_now}, ${organization_id}, null)
      {% else %}
        ${organization_id}
      {% endif %}
      ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_disengaged_clients {
    label: "# Disengaged Clients"
    description: "Number of Disengaged Clients. A disengaged client is a client that is active in the month, doesn't have a slack channel and hadn't any activity during it's segment's assigned engagement widow."
    label_from_parameter: reporting_timeframe
    sql:
      {% if reporting_timeframe._parameter_value == 'year' %}
        iff(${is_year_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'quarter' %}
        iff(${is_quarter_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'month' %}
        iff(${is_month_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_week_last_day_or_now}, ${organization_id}, null)
      {% else %}
        ${organization_id}
      {% endif %}
      ;;
    filters: [is_disengaged : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_clients_with_order_form {
    label: "# Clients with Order Form"
    description: "Number of Clients under an active Order Form in admin."
    label_from_parameter: reporting_timeframe
    sql:
      {% if reporting_timeframe._parameter_value == 'year' %}
        iff(${is_year_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'quarter' %}
        iff(${is_quarter_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'month' %}
        iff(${is_month_last_day_or_now}, ${organization_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_week_last_day_or_now}, ${organization_id}, null)
      {% else %}
        ${organization_id}
      {% endif %}
      ;;
    filters: [has_order_form : "yes"]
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
    sql:${total_disengaged_clients} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: csm_engagement_framework_score_sum {
    label: "Sum of CSM Engagement Portfolio Scores"
    description: "Sum of total engagement framework scores. Used for final score calculation"
    sql:
      {% if reporting_timeframe._parameter_value == 'year' %}
        iff(${is_year_last_day_or_now}, ${csm_engagement_framework_score}, null)
      {% elsif reporting_timeframe._parameter_value == 'quarter' %}
        iff(${is_quarter_last_day_or_now}, ${csm_engagement_framework_score}, null)
      {% elsif reporting_timeframe._parameter_value == 'month' %}
        iff(${is_month_last_day_or_now}, ${csm_engagement_framework_score}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_week_last_day_or_now}, ${csm_engagement_framework_score}, null)
      {% else %}
        ${csm_engagement_framework_score}
      {% endif %}
      ;;
    type: sum
    hidden: yes
    value_format_name: decimal_0
  }

  measure: csm_engagement_framework_score_final {
    label: "CSM Engagement Portfolio Score"
    description: "Final score for the CSM Engagement Framework on the client portfolio. Calculated by the weigthed average of client scores. 4 points if client has an Order Form, 3 points if its Golden and expanding, 2 if Goldenn but not expanding, 1 if it's engaged and 0 for disengaged clients."
    sql:${csm_engagement_framework_score_sum} / nullif(${total_active_clients}, 0) ;;
    type: number
    value_format_name: decimal_3
    drill_fields: [detail*]
  }


#}

}
