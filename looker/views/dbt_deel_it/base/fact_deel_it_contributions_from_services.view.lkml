view: fact_deel_it_contributions_from_services {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_contributions_from_services
   -- if prod -- analytics.deel_it.fact_deel_it_contributions_from_services
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Financial table showing the forecast CM1 margin per service booking. We make some estimated about the TCV and COGs expected for each service type and apply them to each booking. Sibling table to contributions_from_equipment.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: invoice_entry_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/invoicing/invoice-entries/{{value}}](https://admin.app.hofy.com/invoicing/invoice-entries/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.invoice_entry_id ;;
    description: "UUID for the invoice entry that led to this contribution"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "UUID for the customer organization"
  }

  dimension: invoice_entry_type {
    type: string
    group_label: "Invoice Entry"
    sql: ${TABLE}.invoice_entry_type ;;
    description: "The invoice entry type for the contribution"
  }

  dimension: organization_name {
    type: string
    group_label: "Invoice Entry"
    sql: ${TABLE}.organization_name ;;
    description: "Name for the customer organization"
  }

  dimension: cogs_cm1_usd {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_cm1_usd ;;
    description: "Total COGS for this service contribution"
  }

  dimension: cogs_usd_mdm {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_mdm ;;
    description: "COGS contribution for MDM"
  }

  dimension: cogs_usd_non_hofy_device_charge {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_non_hofy_device_charge ;;
    description: "COGS contribution for managing a non hofy device"
  }

  dimension: cogs_usd_saas {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_saas ;;
    description: "COGS for delivering our SaaS offering. Set at 10% of TCV."
  }

  dimension: tcv_usd {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd ;;
    description: "Total booked TCV"
  }

  dimension: tcv_usd_mdm {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_mdm ;;
    description: "TCV booked for MDM sales"
  }

  dimension: tcv_usd_non_hofy_device_charge {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_non_hofy_device_charge ;;
    description: "TCV booked for non hofy device charges"
  }

  dimension: tcv_usd_saas {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_saas ;;
    description: "TCV booked for SaaS fees"
  }

  dimension_group: invoice_time {
    type: time
    label: "Invoice "
    group_label: "Invoice Entry"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.invoice_time ;;
    description: "When we invoiced for this contribution"
  }

  dimension_group: reporting_date {
    type: time
    label: "Reporting "
    group_label: "Invoice Entry"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Date the contribution was booked"
  }

#}

}

