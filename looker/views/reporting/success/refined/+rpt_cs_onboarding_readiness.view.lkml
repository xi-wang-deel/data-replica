include: "../base/rpt_cs_onboarding_readiness.view.lkml"

view: +rpt_cs_onboarding_readiness {

##################
#---PARAMETERS---#
##################

#{
  parameter: expected_go_live_date_parameter {
    type: unquoted
    allowed_value: {
      label: "Sales Expected Go Live Date"
      value: "sales_gld"
    }
    allowed_value: {
      label: "Current Expected Go Live Date"
      value: "current_gld"
    }
    default_value: "sales_gld"
    description: "Select an option for Go Live Date (based on either the Sales Expected Go Live Date or the Current Expected Go Live Date."
  }

  parameter: is_client_readiness_delay_parameter {
    type: unquoted
    allowed_value: {
      label: "Sales Expected Go Live Date"
      value: "sales_gld"
    }
    allowed_value: {
      label: "Current Expected Go Live Date"
      value: "current_gld"
    }
    default_value: "sales_gld"
    description: "Select an option to assess Client Readiness (based on either the Sales Expected Go Live Date or the Current Expected Go Live Date."
  }
#}

##################
#------SETS------#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension_group: expected_go_live_date {
    label: "Expected Go Live Date"
    description: "Expected go-live date of the success plan."
    sql:
    case
      when '{% parameter expected_go_live_date_parameter %}' = 'sales_gld' then to_date(${sales_expected_go_live_date})
      when '{% parameter expected_go_live_date_parameter %}' = 'current_gld' then to_date(${current_expected_go_live_date})
    end
    ;;
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
  }

  dimension: is_client_readiness_delay {
    group_label: "Flags"
    label: "Is Client Readiness Delay"
    description: "Flag that determines whether or not the client's not ready for onboarding on time, based on either the Sales Expected Go Live Date or the Current Expected Go Live Date (depending on the parameter selected)."
    sql:
    case
      when '{% parameter is_client_readiness_delay_parameter %}' = 'sales_gld' then ${is_client_readiness_delay_sales_gld}
      when '{% parameter is_client_readiness_delay_parameter %}' = 'current_gld' then ${is_client_readiness_delay_current_gld}
    end
    ;;
    type: yesno
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }
#}

##################
#----MEASURES----#
##################

#{

  measure: count_unique_keys {
    label: "Count Unique Keys"
    description: "Count of unique combinations of Success Plan ID & Product"
    sql: ${unique_key} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

#}

}
