include: "/looker/views/dbt_product/api/base/fact_external_api_org_activity.view.lkml"
view: +fact_external_api_org_activity {

  measure: organization_count {
    type: count_distinct
    sql: ${organization_id} ;;
  }

}
