include: "/looker/views/dbt_deel_wiki/base/fact_wiki_pages.view.lkml"


view: +fact_wiki_pages {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended wiki pages view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [page_id_link, page_title, owner_group_name, owner_name, is_page_published, is_page_private, page_updated_at_date, page_created_at_date]
  }

#}

#######################
#------PARAMETERS-----#
#######################

#{

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

  dimension: dynamic_timeframe_page_created {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${page_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${page_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${page_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${page_created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field page_created_at. Insert the Timeframe Aggregation Filter to make it work"

  }

  dimension: dynamic_timeframe_page_updated {
    label: "Updated Dynamic Timeframe"
    group_label: "2 - Updated At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${page_updated_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${page_updated_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${page_updated_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${page_updated_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field page_updated_at. Insert the Timeframe Aggregation Filter to make it work"

  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: page_id_link {
    group_label: "1 - Page Details"
    type: string
    sql: ${page_id}  ;;
    html: <a href="https://wiki.deel.network/i/{{ value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to Wiki Page"
  }

  dimension: has_sop_kb_tag {
    label: "Has SOP KB Tag?"
    group_label: "6 - Tags"
    type: yesno
    sql: contains(${tags_list}, 'sop kb')  ;;
    description: "True if Page has SOP KB Tag"
  }

  dimension: has_sales_kb_tag {
    label: "Has Sales KB Tag?"
    group_label: "6 - Tags"
    type: yesno
    sql: contains(${tags_list}, 'sales knowledge base')  ;;
    description: "True if Page has Sales KB Tag"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${page_id} ;;
    drill_fields: [detail*]
  }

 #measure: sum_total_page_views {
 #  label: "Total Page Views"
 #  type: sum
 #  sql: ${total_page_views} ;;
 #  drill_fields: [detail*]
 #  description: "Total aggregated page views"
 #}

#}

}
