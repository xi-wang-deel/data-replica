view: fact_deel_it_service_uptake {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_service_uptake
   -- if prod -- analytics.deel_it.fact_deel_it_service_uptake
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan S' ;;
## Created date:10/23/24;;
## Updated date:03/25/25;;
## Description:'Metric table to compute 2025Q1/2 OKR.;;

#}

##################
#---DIMENSIONS---#
##################

#{


  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    hidden: yes
    description: "Unique key loaded on org, and the invoice id on a given day"
  }

  dimension: hofy_organization_id {
    type: string
    sql: ${TABLE}.hofy_organization_id ;;
    description: "Organization ID"
  }

  dimension: invoice_entry_id {
    type: string
    sql: ${TABLE}.invoice_entry_id ;; # to be fixed since invoices are being modified atm
    description: "Invoice entry which references what kind of service was purchased by the organization."
  }

  dimension: organization_country_name {
    type: string
    sql: ${TABLE}.organization_billing_country_name ;;
    description: "Organization billing country name."
  }

  dimension: _organization_billing_country_code {
    type: string
    sql: ${TABLE}.organization_billing_country_code ;;
    description: "Organization billing country code."
  }

  dimension: service_category {
    type: string
    sql: ${TABLE}.service_category ;;
    description: "The service category which the invoice belongs to. Can be 'equipment_ordering', 'support_services', 'saas', 'lifecycle_management', 'mdm', or 'service_desk'."
  }

  dimension_group: date_day {
    type: time
    label: "Calendar"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_day ;;
    description: "Date (or any less granular time) in which the employees were added / laptops issued"
    allow_fill: no
  }


#}

}
