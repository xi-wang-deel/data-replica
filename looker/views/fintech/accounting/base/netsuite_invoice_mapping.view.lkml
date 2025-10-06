view: netsuite_invoice_mapping {
  sql_table_name: 
   -- if dev -- dev_analytics.accounting.netsuite_invoice_mapping
   -- if prod -- analytics.accounting.netsuite_invoice_mapping
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'Mattia Bolognesi' ;;
## Created date:06/12/25;;
## Updated date:06/12/25;;
## Description:'This view contains the mapping of Netsuite invoices to their adjusted invoice ids,
##              transaction line categories, and other relevant fields for accounting purposes.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: transaction_line_id {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.transaction_line_id ;;
    description: "Transaction line id from int_netsuite_transaction_lines."
  }

  dimension: invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Original invoice_id"
  }

  dimension: adjusted_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.adjusted_invoice_id ;;
    description: "Adjusted invoice id after inferring the logic"
  }

  dimension: journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.journal_entry_id ;;
    description: ""
  }

  dimension: transaction_line_categories {
    type: string
    sql: ${TABLE}.transaction_line_categories ;;
    description: "Full mapping description"
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Category of the mapping"
  }

  dimension: sub_category {
    type: string
    sql: ${TABLE}.sub_category ;;
    description: "Sub category of the mapping"
  }

  dimension: adjusted_invoice_id_pick {
    type: string
    sql: ${TABLE}.adjusted_invoice_id_pick ;;
    description: "Describe which invoice id has been picked."
  }

  dimension: invoice_type {
    type: string
    sql: ${TABLE}.invoice_type ;;
    description: "Type of invoice, one off : child, parent, unknown"
  }

#}

}