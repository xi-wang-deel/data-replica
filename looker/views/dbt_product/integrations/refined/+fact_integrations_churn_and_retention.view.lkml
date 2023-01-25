include: "/looker/views/dbt_product/integrations/base/fact_integrations_churn_and_retention.view.lkml"
view: +fact_integrations_churn_and_retention {

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: count_churned_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_churned_analyzed_month: "yes"]
    description: "count of organizations that deleted integration type in the analyzed month"
  }

  measure: churn_rate {
    type: number
    sql: ${count_churned_organizations}/${count_organizations} ;;
    value_format: "0.00%"
  }

}
