view: rpt_sales_users_comp_by_day {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_commissions.rpt_sales_users_comp_by_day
   -- if prod -- analytics.dbt_commissions.rpt_sales_users_comp_by_day
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:09/10/24;;
## Updated date:09/10/24;;
## Description:'';;

#}

  set: detail {
    fields: [credited_date, sales_rep_name, organization_id, primary_product_code, arr, arr_expansion, arr_new_business, acv_cross_sell, acv_lock_in]
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key generated using date, user_id, organization_id and primary_product_code"
  }

  dimension_group: credited {
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.date ;;
    description: "The credited date"
  }

  dimension: sales_rep_user_id {
    group_label: "> Sales Rep"
    hidden: yes
    type: string
    sql: ${TABLE}.sales_rep_user_id ;;
    description: "Salesforce users who are currently active and have a sales role of AE or GWC"
  }

  dimension: sales_rep_name {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.sales_rep_name ;;
    description: "Name of the user above"
  }

  dimension: organization_id {
    type: number
    hidden: yes
    sql: ${TABLE}.organization_id ;;
    description: "Organization_id from the rpt_sales_crediting_arr and rpt_sales_crediting_bookings tables"
    link: {
      label: "See it in Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product ;;
    description: "This is mapped from the crediting_value_rule and product_category_comp to match the primary codes used by the rest of the business"
  }

  dimension: credited_segment {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_segment ;;
    description: "The region of the credit owner at the time of the credit"
  }

  dimension: credited_region {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_region ;;
    description: "The region of the credit owner at the time of the credit"
  }

  dimension: credited_sub_region {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_sub_region ;;
    description: "The subregion of the credit owner at the time of the credit"
  }

  dimension: credited_owner_team {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_team ;;
    description: "The team of the credit owner at the time of the credit"
  }

  # dimension: credited_owner_email {
  #   group_label: "> Sales Rep"
  #   type: string
  #   sql: ${TABLE}.credited_owner_email ;;
  #   description: "Email of the credit owner"
  # }

  dimension: credited_owner_manager {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_manager ;;
    description: "The Manager of the credit owner at the time of the credit"
  }

  # dimension: credited_owner_current_manager_email_deelhr {
  #   group_label: "> Sales Rep"
  #   type: string
  #   sql: ${TABLE}.credited_owner_current_manager_email_deelhr ;;
  #   description: "DeelHR manager details - this is the current manager not the one at the time of the credit"
  # }

  dimension: credited_owner_job_title {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_job_title ;;
    description: "The job title of the credit owner at the time of the credit"
  }

  dimension: arr {
    group_label: "ARR"
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.arr ;;
    description: "Crediting ARR and Bookings Year 1 ACV."
  }

  dimension: arr_expansion {
    group_label: "ARR"
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.arr_expansion ;;
    description: "Credited ARR, where Credit Status = 'Expansion'"
  }

  dimension: arr_new_business {
    group_label: "ARR"
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.arr_new_business ;;
    description: "Credited ARR, where Credit Status = 'New Business'"
  }

  dimension: acv_cross_sell {
    group_label: "ARR"
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.acv_cross_sell ;;
    description: "Bookings Year 1 ACV, where Product Credit Type = 'Cross Sell'"
  }

  dimension: acv_lock_in {
    group_label: "ARR"
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.acv_lock_in ;;
    description: "Bookings Year 1 ACV, where Product Credit Type = 'existing_product'"
  }

#}

}
