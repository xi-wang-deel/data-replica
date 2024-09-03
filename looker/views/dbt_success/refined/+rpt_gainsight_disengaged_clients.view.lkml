include: "/looker/views/dbt_success/base/rpt_gainsight_disengaged_clients.view.lkml"

view: +rpt_gainsight_disengaged_clients {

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
    default_value: "month"
    description: "Select the timeframe for reporting the metric"
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension_group: reporting_date {
    group_label: "Reporting Date"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "The day which the metric is reported"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: total_active_clients_without_slack_channel {
    label: "# Active Clients"
    description: "Number of Active clients in Gainsight without a Slack channel"
    label_from_parameter: reporting_timeframe
    sql:
      {% if reporting_timeframe._parameter_value == 'month' %}
        iff(${is_last_day_of_month_or_today}, ${account_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_last_day_of_week_or_today}, ${account_id}, null)
      {% else %}
        ${account_id}
      {% endif %}
      ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_disengaged_clients {
    label: "# Disengaged Clients"
    description: "Number of Disengaged Clients by oficial definition"
    label_from_parameter: reporting_timeframe
    sql:
      {% if reporting_timeframe._parameter_value == 'month' %}
        iff(${is_last_day_of_month_or_today}, ${account_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_last_day_of_week_or_today}, ${account_id}, null)
      {% else %}
        ${account_id}
      {% endif %}
      ;;
    filters: [is_disengaged : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_disengaged_clients_30_days {
    label: "# Disengaged Clients - 30 Days Rule"
    description: "Number of Disengaged Clients by 30 days rule"
    label_from_parameter: reporting_timeframe
    sql:
      {% if reporting_timeframe._parameter_value == 'month' %}
        iff(${is_last_day_of_month_or_today}, ${account_id}, null)
      {% elsif reporting_timeframe._parameter_value == 'week' %}
        iff(${is_last_day_of_week_or_today}, ${account_id}, null)
      {% else %}
        ${account_id}
      {% endif %}
      ;;
    filters: [is_disengaged_30_days : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_disengaged_clients {
    label: "% Disengaged Clients"
    description: "% of Disengaged Clients"
    sql:${total_disengaged_clients} / nullif(${total_active_clients_without_slack_channel}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: perc_disengaged_clients_30_days {
    label: "% Disengaged Clients - 30 Days Rule"
    description: "% of Disengaged Clients"
    sql:${total_disengaged_clients_30_days} / nullif(${total_active_clients_without_slack_channel}, 0) ;;
    type: number
    value_format_name: percent_2
  }

#}

}
