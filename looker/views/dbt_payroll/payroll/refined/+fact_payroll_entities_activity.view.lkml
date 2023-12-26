include: "/looker/views/dbt_payroll/payroll/base/*.view.lkml"
view: +fact_payroll_entities_activity {


#########################
#---PARAMETERS ---#
#########################

  parameter: date_granularity {
    type: unquoted
    description: "Filter to select the date granularity for the measures"
    default_value: "date"
    allowed_value: {
      label: "Day"
      value: "date"
    }
    allowed_value: {
      label: "Week"
      value: "week"
    }
    allowed_value: {
      label: "Month"
      value: "month"
    }
    allowed_value: {
      label: "Year"
      value: "year"
    }
  }


#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: dynamic_timeframe {
    label_from_parameter: date_granularity
    description: "Calendar date to track entities with payroll based in the filter selected in Date Granularity"
    sql:
      {% if date_granularity._parameter_value == "week" %} ${date_week}
      {% elsif date_granularity._parameter_value == "month" %} ${date_month}
      {% elsif date_granularity._parameter_value == "year" %} ${date_year}
      {% else %} ${date_date}
      {% endif %}
      ;;
  }

#########################
#---CUSTOM MEASURES---#
#########################

  measure: count_payroll_entities {
    type: count_distinct
    label: "Total Entities"
    group_label: "Count Entities"
    description: "Count of entities with payroll regardless of the type of payroll product "
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: count_gp_payroll_entities {
    type: count_distinct
    label: "GP Entities"
    group_label: "Count Entities"
    description: "Count of GP entities with payroll"
    sql: ${payroll_legal_entity_id} ;;
    filters: [experience_type: "GP"]
    drill_fields: [detail*]
  }

  measure: count_eor_payroll_entities {
    type: count_distinct
    label: "EOR Entities"
    group_label: "Count Entities"
    description: "Count of EOR entities with payroll"
    sql: ${payroll_legal_entity_id} ;;
    filters: [experience_type: "EOR"]
    drill_fields: [detail*]
  }

  measure: count_peo_payroll_entities {
    type: count_distinct
    label: "PEO Entities"
    group_label: "Count Entities"
    description: "Count of PEO entities with payroll"
    sql: ${payroll_legal_entity_id} ;;
    filters: [experience_type: "PEO"]
    drill_fields: [detail*]
  }

  measure: count_payroll_cycle {
    type: count_distinct
    description: "Count of distinct payroll cycles"
    sql: ${payroll_event_id} ;;
    drill_fields: [detail*]
  }

  measure: count_payroll_organization {
    group_label: "Count Organization"
    label: "Total Organization"
    type: count_distinct
    description: "Count of distinct GP organization with at least one GP entity with payroll cycle"
    sql: ${dim_legal_entity.organization_id} ;;
    drill_fields: [detail*]
  }

  measure: count_gp_payroll_organization {
    group_label: "Count Organization"
    label: "GP Organization"
    type: count_distinct
    description: "Count of distinct GP organization with at least one GP entity with payroll cycle"
    sql: ${dim_legal_entity.organization_id} ;;
    filters: [experience_type: "GP"]
    drill_fields: [detail*]
  }

  measure: count_eor_payroll_organization {
    group_label: "Count Organization"
    label: "EOR Organization"
    type: count_distinct
    description: "Count of distinct EOR organization with at least one EOR entity with payroll cycle"
    sql: ${dim_legal_entity.organization_id} ;;
    filters: [experience_type: "EOR"]
    drill_fields: [detail*]
  }

  measure: count_peo_payroll_organization {
    group_label: "Count Organization"
    label: "PEO Organization"
    type: count_distinct
    description: "Count of distinct PEO organization with at least one PEO entity with payroll cycle"
    sql: ${dim_legal_entity.organization_id} ;;
    filters: [experience_type: "PEO"]
    drill_fields: [detail*]
  }
}
