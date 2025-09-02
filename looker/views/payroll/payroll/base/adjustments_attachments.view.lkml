view: adjustments_attachments {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.adjustments_attachments
    -- if prod -- analytics.payroll.adjustments_attachments
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Isabel Rojas
## Created date: 01/09/25
## Updated date: 01/09/25
## Description: Table to join adjustments and attachments

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
    description: "Primary key for the table."
  }

  dimension: adjustment_id {
    type: string
    sql: ${TABLE}."ADJUSTMENT_ID" ;;
    description: "FK to adjustments."
  }

  dimension: attachment_id {
    type: string
    sql: ${TABLE}."ATTACHMENT_ID" ;;
    description: "FK to attachments."
  }

#}

}
