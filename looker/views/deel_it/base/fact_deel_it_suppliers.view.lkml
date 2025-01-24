view: fact_deel_it_suppliers {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_suppliers
   -- if prod -- analytics.deel_it.fact_deel_it_suppliers
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Master list of all Deel ITs suppliers including where they operate, their credit and payment terms.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: id {
    primary_key: yes
    type: string
    label: "Supplier ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for the supplier"
  }

  dimension: allowed_currencies {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.allowed_currencies ;;
    description: "List of XXX currency symbols that this supplier works in. Stored as a comma separated string."
  }

  dimension: countries {
    type: string
    group_label: "Location"
    sql: ${TABLE}.countries ;;
    description: "List of countries this supplier delivers to. Stored as a comma separated string."
  }

  dimension: legal_name {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.legal_name ;;
    description: "Legal entity name of the supplier"
  }

  dimension: payment_term {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.payment_term ;;
    description: "Supplier specific payment terms"
  }

  dimension: primary_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.primary_currency ;;
    description: "Primary currency for fields in this table"
  }

  dimension: supplier_billing_country_code {
    type: string
    group_label: "Location"
    sql: ${TABLE}.supplier_billing_country_code ;;
    description: "Country code for the suppliers billing address"
  }

  dimension: supplier_billing_country_name {
    type: string
    group_label: "Location"
    sql: ${TABLE}.supplier_billing_country_name ;;
    description: "Country name for the suppliers billing address"
  }

  dimension: supplier_name {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_name ;;
    description: "Alias or trading name of the supplier"
  }

  dimension: supplier_type {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_type ;;
    description: "Whether the supplier is in a core or non core country. Core suppliers generally ship products to our warehouses, non core suppliers generally ship direct to customers.
select distinct supplier_type from marts.dim_suppliers"
  }

  dimension: credit_limit_amount {
    type: number
    group_label: "Credit"
    sql: ${TABLE}.credit_limit_amount ;;
    description: "Hofys available credit limit with this supplier, in the currency of primary_currency."
  }

  dimension: unlimited_credit {
    type: yesno
    group_label: "Credit"
    sql: ${TABLE}.unlimited_credit ;;
    description: "Whether Hofy has unlimited credit with this supplier"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Supplier"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "When the supplier was entered into our system"
  }

#}

}

