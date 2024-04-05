
view: tickets_tag {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__tickets_tag
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__tickets_tag
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets tags base model;;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    hidden: yes
    primary_key: yes
    sql: concat (${tag} , cast(${ticket_id} as string)) ;;
  }

  dimension: tag {
    type: string
    sql: ${TABLE}.tag ;;
  }

  dimension: ticket_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    type: count
    drill_fields: [tickets.id]
  }

  #}

}
