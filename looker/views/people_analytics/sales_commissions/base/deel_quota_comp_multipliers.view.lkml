view: deel_quota_comp_multipliers {
 sql_table_name:
  -- if dev -- dev_people_analytics.dbt_sales_commissions.deel_quota_comp_multipliers
  -- if prod -- people_analytics.dbt_sales_commissions.deel_quota_comp_multipliers
  ;;


##################
#---VIEW ADMIN---#
##################


#{


## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:10/30/24;;
## Updated date:10/30/24;;
## Description:'This model contais the aggregation of the Quota and Attainment per Sales Rep over time.';;


#}


##################
#---DIMENSIONS---#
##################


#{


 dimension: unique_key {
   type: string
   primary_key: yes
   group_label: "IDs"
   sql: ${TABLE}.unique_key ;;
   description: "Unique Id based on 'captivateiq_employee_id', 'quota_category', 'quota_sub_category' and 'quota_start_date'"
 }


 dimension: quota_source {
   type: string
   group_label: "Quota"
   sql: ${TABLE}.quota_source ;;
   description: "Represents the source of the Quota. After 2024-10-01 it comes directly from CIQ. Before that comes from a seed."
 }


 dimension: quota_half_year {
   group_label: "Dates"
   type: date
   sql: ${TABLE}.quota_half_year_start_date ;;
   description: "Half Year related to the quota. Can be used for grouping quota"
 }


 dimension: quota_quarter_start_date {
   group_label: "Dates"
   hidden:  yes
   type: date
   sql: ${TABLE}.quota_quarter_start_date ;;
   description: "Quarter related to the quota. Can be used for grouping data"
 }

  dimension: quota_month_start_date {
    group_label: "Dates"
    hidden:  yes
    type: date
    sql: ${TABLE}.quota_month_start_date ;;
    description: "Month related to the quota. Can be used for grouping data"
  }

 dimension_group: quota {
   group_label: "Dates"
  description: "Date of the quota and attainemnt"
   type: time
   timeframes: [
     date,
     week,
     month,
     quarter,
     year
   ]
   sql: CAST(${TABLE}.date AS TIMESTAMP_NTZ) ;;
   drill_fields: [detail*]
 }


 dimension: employee_start_date {
   group_label: "Dates"
   type: date
   sql: ${TABLE}.employee_start_date ;;
   description: "Start Date of the latest position of the Sales Rep"
 }


 dimension: captivateiq_employee_id {
   group_label: "IDs"
   type: string
   sql: ${TABLE}.captivateiq_employee_id ;;
   description: "User Id from CaptivateIQ"
 }


 dimension: user_id {
   group_label: "IDs"
   type: string
   sql: ${TABLE}.user_id ;;
   description: "Salesforce User ID"
 }


 dimension: manager_id {
   group_label: "IDs"
   type: string
   sql: ${TABLE}.manager_id ;;
   description: "Manager ID of the Salesforce User ID"
 }


 dimension: name {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.name ;;
   description: "Name of the Salesforce User"
 }


 dimension: email {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.email ;;
   description: "Email of the Salesforce User"
 }


 dimension: title {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.title ;;
   description: "Title of the Salesforce User"
 }


 dimension: region {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.region ;;
   description: "Region of the Salesforce User"
 }


 dimension: sub_region {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.sub_region ;;
   description: "Sub Region of the Salesforce User"
 }


 dimension: segment {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.segment ;;
   description: "Segment of the Salesforce User"
 }


 dimension: role {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.role ;;
   description: "Role of the Salesforce User"
 }


 dimension: sales_role {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.sales_role ;;
   description: "Sales Role of the Salesforce User"
 }


 dimension: manager {
   group_label: "Sales Rep"
   type: string
   sql: ${TABLE}.manager ;;
   description: "Manager Name of the Salesforce User"
 }

  dimension: is_manager {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.is_manager ;;
    description: "True is the User is a Sales Manager"
  }

 dimension: quota_category {
   group_label: "Quota"
   type: string
   sql: ${TABLE}.quota_category ;;
   description: "Based on the Type of deal, can be Bookings or ARR"
 }


 dimension: quota_sub_category {
   group_label: "Quota"
   type: string
   sql: ${TABLE}.quota_sub_category ;;
   description: "Based on the Lifecylce of the deal, can be New Business, Expansion or Cross Sell"
 }


 dimension: monthly_quota_weighting {
   group_label: "Quota"
   type: number
   sql: ${TABLE}.monthly_quota_weighting ;;
   description: "Weight of the Quota Category"
   value_format_name: percent_2
 }


 dimension: monthly_quota_ramping {
   group_label: "Quota"
   type: number
   sql: ${TABLE}.monthly_quota_ramping ;;
   description: "Ramping of the Sales Rep in that month"
   value_format_name: percent_3
   drill_fields: [detail*]
 }


 dimension: half_year_quota {
   group_label: "Quota"
   type: number
   sql: ${TABLE}.half_year_quota ;;
   description: "Sum of the Monthly quota to get the full half year Quota"
   value_format_name: usd_0
 }


 dimension: quarter_quota {
   group_label: "Quota"
   type: number
   sql: ${TABLE}.quarter_quota ;;
   description: "Sum of the Monthly quota to get the full quarter Quota"
   value_format_name: usd_0
 }


 dimension: month_quota {
   group_label: "Quota"
   type: number
   sql: ${TABLE}.month_quota ;;
   description: "This value represents the quota divided per month"
   value_format_name: usd_0
 }

  dimension: daily_quota {
    group_label: "Quota"
    type: number
    sql: ${TABLE}.quota_daily ;;
    description: "This value represents the quota divided per day"
    value_format_name: usd_0
  }

   dimension: half_year_attainment {
   group_label: "Attainment"
   type: number
   sql: ${TABLE}.half_year_attainment ;;
   description: "Attainment represents the crediting values (ARR and Bookings) with the multipliers applied to it. Mutlipliers are applied based on the number of years of the deal and the number of products per deal."
   value_format_name: usd_0
 }


 dimension: quarter_attainment {
   group_label: "Attainment"
   type: number
   sql: ${TABLE}.quarter_attainment ;;
   description: "Attainment represents the crediting values (ARR and Bookings) with the multipliers applied to it. Mutlipliers are applied based on the number of years of the deal and the number of products per deal."
   value_format_name: usd_0
 }


 dimension: month_attainment {
   group_label: "Attainment"
   type: number
   sql: ${TABLE}.month_attainment ;;
   description: "Attainment represents the crediting values (ARR and Bookings) with the multipliers applied to it. Mutlipliers are applied based on the number of years of the deal and the number of products per deal."
   value_format_name: usd_0
 }

  dimension: daily_attainment {
    group_label: "Attainment"
    type: number
    sql: ${TABLE}.daily_attainment ;;
    description: "Attainment represents the crediting values (ARR and Bookings) with the multipliers applied to it. Mutlipliers are applied based on the number of years of the deal and the number of products per deal."
    value_format_name: usd_0
  }

  dimension: half_quota_year_attainment {
    group_label: "Quota Attainment"
    type: number
    sql: ${TABLE}.half_year_quota_attainment ;;
    description: "Quota Attainment represents percentage of the Quota already attained"
    value_format_name: percent_2
  }


  dimension: quarter_quota_attainment {
    group_label: "Quota Attainment"
    type: number
    sql: ${TABLE}.quarter_quota_attainment ;;
    description: "Quota Attainment represents percentage of the Quota already attained"
    value_format_name: percent_2
  }


  dimension: month_quota_attainment {
    group_label: "Quota Attainment"
    type: number
    sql: ${TABLE}.month_quota_attainment ;;
    description: "Quota Attainment represents percentage of the Quota already attained"
    value_format_name: percent_2
  }

  dimension: daily_quota_attainment {
    group_label: "Quota Attainment"
    type: number
    sql: ${TABLE}.daily_quota_attainment ;;
    description: "Quota Attainment represents percentage of the Quota already attained"
    value_format_name: percent_2
  }


 measure: count {
  hidden: yes
   type:  count
 }


 set: detail {
   fields: [
     quota_half_year, quota_quarter, quota_month,quota_week, user_id, name, manager, region, sub_region, segment, quota_category, quota_sub_category, daily_quota, daily_attainment   ]
 }


}
