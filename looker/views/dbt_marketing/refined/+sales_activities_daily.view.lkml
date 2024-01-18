include: "/looker/views/dbt_marketing/base/sales_activities_daily.view.lkml"


view: +sales_activities_daily {

  measure: win_rate {
    group_label: "Opportunities"
    label: "% Opportunity Win Rate"
    type: number
    sql: ${num_opportunities_closed_won} / nullif(${num_opportunities_closed_won} + ${num_opportunities_closed_lost}, 0)  ;;
  }

}
