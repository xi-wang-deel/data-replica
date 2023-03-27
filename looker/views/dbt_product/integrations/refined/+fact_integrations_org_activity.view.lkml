include: "/looker/views/dbt_product/integrations/base/fact_integrations_org_activity.view.lkml"
view: +fact_integrations_org_activity {

  measure: organization_count {
    type: count_distinct
    sql: ${organization_id} ;;
  }
}
