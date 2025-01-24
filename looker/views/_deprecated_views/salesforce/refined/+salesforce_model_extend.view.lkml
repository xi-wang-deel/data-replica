include: "../base/salesforce_model.view.lkml"

view: salesforce_model_extend {
  extends: [salesforce_model]

  measure: d_avg_sales_cycle_days {
    group_label: "Dynamic Measures"
    type: average
    precision: 2
    sql:
    case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then
          case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."CLOSE_DATE")
              then ${days_sales_cycle} end
        else
          ${days_sales_cycle}
        end;;
  }

  measure: d_opp_demo_booked {
    group_label: "Dynamic Measures"
    type: sum
    sql:
      case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then
          case when ${opportunity_id} is not null
            and ${shared_first_demo_date_date} is not null
            and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
            then 1 else 0 end
        else
          case when ${opportunity_id} is not null
            and ${shared_first_demo_date_date} is not null
            then 1 else 0 end
      end;;
  }

  measure: d_opp_closed_won {
    group_label: "Dynamic Measures"
    type: sum
    sql:
      case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then
          case when ${is_closed} = true
            and ${is_won} = true
            and date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${opportunity_created_raw})
            then 1 else 0 end
        else
          case when ${is_closed} = true
            and ${is_won} = true
            then 1 else 0 end
        end;;
  }




 }
