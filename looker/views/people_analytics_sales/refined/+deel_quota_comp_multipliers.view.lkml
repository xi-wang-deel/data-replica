

include: "/looker/views/people_analytics_sales/base/deel_quota_comp_multipliers.view.lkml"


view: +deel_quota_comp_multipliers {

  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: quota_period {
    group_label: "Parameters"
    description: "Parameter to change the granularity of the data"
    type: string
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
    allowed_value: {label: "Half Year" value: "Half Year"}
  }

  parameter: quota_options {
    group_label: "Parameters"
    description: "Parameter to update the Options of quota, depending on Role, Measure and Type"
    type: string
    allowed_value: {label: "AE ARR New Biz" value: "AE_ARR_New_Biz"}
    allowed_value: {label: "AE ARR Expansion" value: "AE_ARR_Expansion"}
    allowed_value: {label: "AE Bookings" value: "AE_Bookings"}
    allowed_value: {label: "GWC ARR Expansion" value: "GWC_ARR_Expansion"}
    allowed_value: {label: "GWC Bookings Cross Sell" value: "GWC_Bookings_Cross_Sell"}
    default_value: "AE_ARR_New_Biz"
    }

  ############################
  #---   Dynamic Fields   ---#
  ############################

  dimension: combined_filter_logic {
    hidden: yes
    description: "Filter used at explore level to filter the data based on the Quota Options"
    type: yesno
    sql: CASE
          WHEN {% parameter quota_options %} = 'AE_ARR_New_Biz'
                AND ${sales_role} = 'AE' and ${quota_category} = 'ARR' and ${quota_sub_category} = 'new_logo' THEN TRUE
          WHEN {% parameter quota_options %} = 'AE_ARR_Expansion'
                AND ${sales_role} = 'AE' and ${quota_category} = 'ARR' and ${quota_sub_category} = 'expansion' THEN TRUE
          WHEN {% parameter quota_options %} = 'AE_Bookings'
                AND ${sales_role} = 'AE' and ${quota_category} = 'Bookings' and ${quota_sub_category} = 'new_logo' THEN TRUE
          WHEN {% parameter quota_options %} = 'GWC_ARR_Expansion'
                AND ${sales_role} = 'GWC' and ${quota_category} = 'ARR' and ${quota_sub_category} = 'expansion' THEN TRUE
          WHEN {% parameter quota_options %} = 'GWC_Bookings_Cross_Sell'
                AND ${sales_role} = 'GWC' and ${quota_category} = 'Bookings' and ${quota_sub_category} = 'cross_sell' THEN TRUE
          ELSE FALSE
        END ;;
  }


  dimension: d_quota_date {
    group_label: "Dynamic Dimension"
    label: "Dynamic Quota Date - String"
    label_from_parameter: quota_period
    description: "Dimension to select the quota start date based on the Quota Period selected. String field to allow for pivot."
    type: string
    sql:
      case
        when {% parameter quota_period %} = 'Month' then to_char(${quota_month_start_date})
        when {% parameter quota_period %} = 'Quarter' then to_char(${quota_quarter_start_date})
        when {% parameter quota_period %} = 'Half Year' then to_char(${quota_half_year})
      end ;;
  }

  dimension: d_quota_date_only {
    group_label: "Dynamic Dimension"
    label: "Dynamic Quota Date"
    label_from_parameter: quota_period
    description: "Dimension with date format from the Dynamic Quota Date. Date field to allow for filtering and drill down"
    type: date
    sql: cast(${d_quota_date} as DATE) ;;
  }

  dimension: d_quota_attainment {
    group_label: "Dynamic Dimension"
    label: "Dynamic {% parameter quota_period %} Quota Attainment"
    description: "Dynamic Quota Attainemnt based on the Quota Period Selected"
    type: string
    sql:
      case
        when {% parameter quota_period %} = 'Month' then to_char(${month_quota_attainment})
        when {% parameter quota_period %} = 'Quarter' then to_char(${quarter_quota_attainment})
        when {% parameter quota_period %} = 'Half Year' then to_char(${half_year_attainment})
      end ;;
  }

dimension: d_quota_attainment_grouped {
  group_label: "Dynamic Dimension"
  label: "Dynamic {% parameter quota_period %} Quota Attainment Group"
  description: "Grouped Quota attainment to allow the creation of buckets"
  type: string
  sql:
      case
        when ${d_quota_attainment}*1 > 1.5  then '150%+'
        when ${d_quota_attainment}*1 > 1    then '100%+'
        when ${d_quota_attainment}*1 > 0.75 then '075%+'
        when ${d_quota_attainment}*1 > 0.5  then '050%+'
        when ${d_quota_attainment}*1 > 0.25 then '025%+'
        when ${d_quota_attainment}*1 > 0    then '000%+'
      end ;;
}

dimension: ramping_status {
  group_label: "Sales Rep"
  description: "Describes if a Sales Rep is ramping or ramped. The logic comes from CIQ directly."
  type:  string
  sql:  case when ${monthly_quota_ramping} = 1 then 'Ramped'
  when ${monthly_quota_ramping} > 0 then 'Ramping' end ;;
}

 measure: sum_daily_quota {
  description: "Sum of the quota for each day. Allows for aggregation at any granularity"
   type: sum
   sql:  ${daily_quota};;
   value_format_name: usd
   drill_fields: [detail*]
   }


 measure: sum_daily_attainment {
  description: "Sum of the attainment for each day. Allows for aggregation at any granularity"
   type: sum
   sql: ${daily_attainment} ;;
   value_format_name: usd
   drill_fields: [detail*]
 }


 measure: count_distinct_users {
  description: "Distinct Count of users"
   type: count_distinct
   sql: ${user_id} ;;
   drill_fields: [detail*]
 }




 }
