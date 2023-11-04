include: "/looker/views/dbt_product/integrations/base/fact_integrations.view.lkml"
view: +fact_integrations {

  dimension: integration_surrogate_key {
    primary_key: yes
  }

  measure: count_integrations {
    type: count_distinct
    sql: ${integration_surrogate_key} ;;
  }

  measure: count_activated_integrations {
    type: count_distinct
    sql: ${integration_surrogate_key};;
    filters: [is_activated_same_month: "yes"]
  }

  measure: activation_rate {
    type: number
    sql: ${count_activated_integrations}/${count_integrations} ;;
    value_format: "0.00%"
    description: "integrations added and activated in the same month over integrations added that month"
  }

  measure: avg_time_to_activation_minute {
    type: average
    sql: iff(${time_to_activation_minute}=0, 1, ${time_to_activation_minute}) ;;
    value_format: "0.## "
  }

  measure: count_unique_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

}
