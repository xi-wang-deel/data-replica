include: "/looker/views/dbt_eor/base/eor_adjustment_requests.view.lkml"
view: +eor_adjustment_requests {
  dimension: adjustment_request_id {
    primary_key: yes
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Parameters
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  parameter: grouping {
    group_label: "Parameters"
    description: "Parameter utilized to switch between various adjustment dimensions."
    type: unquoted
    allowed_value: {label: "Aggregate" value: "none"}
    allowed_value: {label: "Employment Country" value: "country"}
    allowed_value: {label: "Adjustment Category Group" value: "category_group"}
    allowed_value: {label: "Adjustment Category" value: "category"}
    allowed_value: {label: "Escalation Reason" value: "escalation_reason"}
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Dynamic Fields
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: dynamic_grouping {
    group_label: "Dynamic Fields"
    description: "Dimension field used to change the grouping field by parameter selection."
    label_from_parameter: grouping
    sql:
          {% if grouping._parameter_value == 'category_group' %}
            ${adjustment_category_group_name}
          {% elsif grouping._parameter_value == 'category' %}
            ${adjustment_category_name}
          {% elsif grouping._parameter_value == 'country' %}
            ${eor_contracts_base.employment_country}
          {% elsif grouping._parameter_value == 'escalation_reason' %}
            ${last_verification_escalation_reason}
          {% elsif grouping._parameter_value == 'none' %}
            'Aggregate'
          {% else %}
            NULL
          {% endif %} ;;
  }
  }
