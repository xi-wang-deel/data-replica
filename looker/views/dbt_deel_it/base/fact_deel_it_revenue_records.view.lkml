view: fact_deel_it_revenue_records {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_revenue_records
   -- if prod -- analytics.deel_it.fact_deel_it_revenue_records
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Individual revenue records to mimic what gets posted to the Netsuite accounts. Where they exist we use the revenue recognition records that get posted to the journal, where they do not we use invoice entries. This allows us to get a historic daily view of recognised revenue. Note that revenue records for a month are timestamped by date but aren't actually created until after month end, therefore current month values are generally underestimates.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Foreign key for the contract against which this revenue is recognised. Null for revenue not associated with any contract."
  }

  dimension: invoice_entry_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_entry_id ;;
    description: "Foreign key for the I invoice entry against which this revenue was realised. For revenue records we get only from invoicing this is the primary key, but for revenue records where we have a revenue recognition record there are multiple rows per invoice entry because we recognise revenue daily."
  }

  dimension: invoice_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/invoicing/invoices/{{value}}/details](https://admin.app.hofy.com/invoicing/invoices/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.invoice_id ;;
    description: "Foreign key for the invoice containing the invoice entry against which this revenue was realised."
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key for customer organization"
  }

  dimension: revenue_stream_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Foreign key for the Deel revenue stream ID"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment in hofy pre-acquisition style"
  }

  dimension: deel_customer_type {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.deel_customer_type ;;
    description: "We track different types of deel customers. We have deel itself, then customers refered through Deel, customers who came through the deel API and customers who have nothing to do with deel at all."
  }

  dimension: end_user_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.end_user_country_code ;;
    description: "Country code for the declared address of the user"
  }

  dimension: end_user_state {
    type: string
    group_label: "User"
    sql: ${TABLE}.end_user_state ;;
    description: "US State for the declared address of the user. This is used in calculating US taxes for Hofy / Deel IT."
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy subsidiary that is realising the revenue"
  }

  dimension: invoice_entry_type {
    type: string
    group_label: "Revenue"
    sql: ${TABLE}.invoice_entry_type ;;
    description: "Type of revenue realised using the legacy hofy categories"
  }

  dimension: new_revenue_type {
    type: string
    group_label: "Revenue"
    sql: ${TABLE}.new_revenue_type ;;
    description: "Whether this revenue is withing the first 3 months of a customer organization placing their first order"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the customer organization"
  }

  dimension: revenue_stream_name {
    type: string
    group_label: "Revenue"
    sql: ${TABLE}.revenue_stream_name ;;
    description: "Name of the Deel revenue stream to which this revenue is assigned"
  }

  dimension: source_table {
    type: string
    group_label: "Revenue"
    sql: ${TABLE}.source_table ;;
    description: "Either revenue_recognition or invoice_entries. Tells us where we got the revenue record from."
  }

  dimension: arr_simple_gbp {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.arr_simple_gbp ;;
    description: "ARR contribution from this record in GBP. Called simpled because it's 12x the revenue, whereas pre acquisition Hofy had a more complex way of computing ARR."
  }

  dimension: arr_simple_usd {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.arr_simple_usd ;;
    description: "ARR contribution from this record in USD. Called simpled because it's 12x the revenue, whereas pre acquisition Hofy had a more complex way of computing ARR."
  }

  dimension: revenue_gbp {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.revenue_gbp ;;
    description: "Revenue from this record in GBP"
  }

  dimension: revenue_usd {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.revenue_usd ;;
    description: "Revenue from this record in USD"
  }

  dimension: is_deel {
    type: yesno
    group_label: "Organization"
    sql: ${TABLE}.is_deel ;;
    description: "Whether this revenue is from deel. We filter this out when computing revenue post acqusition to avoid double counting."
  }

  dimension_group: cohort_start_date {
    type: time
    label: "Cohort Start "
    group_label: "Organization"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cohort_start_date ;;
    description: "For this customer organization, in what month did they place their first order. Used for producing cohort charts in the visualisation layer."
  }

  dimension_group: reporting_date {
    type: time
    label: "Revenue Recognition "
    group_label: "Revenue"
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
    description: "Date on which the revenue was realised."
  }

#}

}

