include: "dim_salesforce_user.view"

view: dim_salesforce_user_extend {
  extends: [dim_salesforce_user]

  dimension: dynamic_sales_group{
    label: "Dynamic Dimension"
  ##  label_from_parameter: parameters_revops.sales_heirarchy_rollup
  ##  type: string
    sql:
      case
        when {% parameter parameters_revops.sales_heirarchy_rollup %} = 'Sales Leader' then ${sales_lead}
        when {% parameter parameters_revops.sales_heirarchy_rollup %} = 'Region' then ${region}
        when {% parameter parameters_revops.sales_heirarchy_rollup %} = 'Segment' then ${segment}
      end ;;
##     {% if parameters_revops.sales_heirarchy_rollup._parameter_value == "'Sales Leader'" %}
##       ${sales_lead}
##    {% elsif parameters_revops.sales_heirarchy_rollup._parameter_value == "'Region'" %}
##        ${region}
##      {% else %}
##        ${segment}
##      {% endif %};;
  }



 }
