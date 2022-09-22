include: "fact_revenues.view"

view: fact_revenue_ro_extend {
  extends: [revenues]

  measure: d_revenue_in_usd{
    group_label: "Dynamic Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0"
    sql:
      {% if parameters_revops.metric_aggregation_level._parameter_value == "'MTD'" %}
        CASE
          WHEN date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${revenue_raw}) THEN ${revenue_usd}
          ELSE NULL
          END
      {% else %}
        ${revenue_usd}
      {% endif %};;

##     case
##        when {% parameter metric_aggregation_level %} = 'MTD' then
##          case
##            when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${revenue_raw}) THEN ${revenue_usd}
##        end
##        else ${revenue_usd}
##     end ;;
  }

 }
