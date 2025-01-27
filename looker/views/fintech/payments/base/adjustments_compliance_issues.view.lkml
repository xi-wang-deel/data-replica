view: adjustments_compliance_issues {
  sql_table_name:
   -- if dev -- dev_analytics.payments.adjustments_compliance_issues
   -- if prod -- analytics.payments.adjustments_compliance_issues
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 01/27/25
## Updated date: 01/27/25
## Description: Table containing the compliance issues of adjustments

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: adjustment_compliance_issue_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.adjustment_compliance_issue_id ;;
    description: "PK of compliance issues of adjustments"
  }

  dimension: adjustment_id {
    type: number
    sql: ${TABLE}.adjustment_id ;;
    description: "Fk link to adjustments table"
  }

  dimension: issue {
    type: string
    sql: ${TABLE}.issue ;;
    description: "Description of issue"
  }

  dimension: permitted_document_types {
    type: string
    sql: ${TABLE}.permitted_document_types ;;
    description: "Permitted document types"
  }

  dimension_group: created_at {
    type: time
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
    description: "Created at timestamp"
  }

  dimension_group: _fivetran_synced {
    hidden: yes
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}._fivetran_synced ;;
    description: "fivetran synced timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_compliance_issues {
    type: count_distinct
    sql: ${adjustment_compliance_issue_id} ;;
    description: "The number of compliance issues"
  }

#}

}
