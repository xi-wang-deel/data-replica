# #include: "tickets.explore.lkml"
 #include: "ticket_comment_response_times.view.lkml"
 #
 #view: ticket_comment_response_times {
 #  #extension: required
 #  derived_table: {
 #    explore_source: tickets {
 #      column: created_time { field: tickets_comment.created_raw }
 #      column: ticket_id { field: tickets.id }
 #      column: id { field: tickets_comment.id }
 #      column: body { field: tickets_comment.body }
 #      column: user_id { field: tickets_comment.user_id }
 #      column: is_agent { field: tickets_commenter.is_agent }
 #
 #      derived_column: next_agent_response_time {
 #        sql:  IFF(CASE WHEN LAG(is_agent = TRUE,1) OVER (PARTITION BY ticket_id ORDER BY created_time ASC) IS NULL
 #                  OR (LAG(is_agent = TRUE,1) OVER (PARTITION BY ticket_id ORDER BY created_time ASC) = TRUE AND is_agent = FALSE)
 #                  THEN 1
 #                 ELSE 0
 #                 END = 1,
 #                 -- Can replace the first_value input with a "is_suppport_agent" flag after building DT
 #                 FIRST_VALUE(CASE WHEN is_agent = TRUE THEN created_time ELSE NULL END IGNORE NULLS) OVER (PARTITION BY ticket_id ORDER BY created_time ASC ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING), NULL) ;;
 #      }
 #      derived_column: responding_agent_id {
 #        sql: IFF(CASE WHEN LAG(is_agent = TRUE,1) OVER (PARTITION BY ticket_id ORDER BY created_time ASC) IS NULL
 #                  OR (LAG(is_agent = TRUE,1) OVER (PARTITION BY ticket_id ORDER BY created_time ASC) = TRUE AND is_agent = FALSE)
 #                  THEN 1
 #                 ELSE 0
 #                 END = 1,
 #                 -- Can replace the first_value input with a "is_suppport_agent" flag after building DT
 #                 FIRST_VALUE(CASE WHEN is_agent = TRUE THEN user_id ELSE NULL END IGNORE NULLS) OVER (PARTITION BY ticket_id ORDER BY created_time ASC ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING), NULL) ;;
 #      }
 #      derived_column: first_response {
 #        sql: CASE WHEN ROW_NUMBER() OVER (PARTITION BY ticket_id ORDER BY created_time ASC) = 1 THEN TRUE ELSE FALSE END ;;
 #      }
 #
 #      filters: {
 #        field: tickets_comment.public
 #        value: "Yes"
 #      }
 #    }
 #  }
 #  dimension_group: created {
 #    type: time
 #    sql: ${TABLE}.created_time ;;
 #  }
 #  dimension: ticket_id {
 #    type: number
 #  }
 #  dimension: id {
 #    type: number
 #    primary_key: yes
 #  }
 #  dimension: body {}
 #  dimension: user_id {
 #    type: number
 #  }
 #  dimension: is_agent {
 #    label: "Ticket Commenter Is Agent (Yes / No)"
 #    type: yesno
 #  }
 #
 #  dimension_group: next_agent_response {
 #    type: time
 #    sql: ${TABLE}.next_agent_response_time ;;
 #  }
 #
 #  # Needs refactoring, for now, we'll use the straight difference in timestamps
 #  dimension: response_time {
 #    label: "In Hours (includes weekends by default)"
 #    type: number
 #    sql: TIMESTAMPDIFF(minutes,${created_raw},${next_agent_response_raw} ) ;;
 #    #   sql: (((UNIX_DATE(DATE(${next_agent_response_raw})) - UNIX_DATE(DATE(${created_raw}))) + 1)
 #    # -((EXTRACT(WEEK FROM ${next_agent_response_raw}) - EXTRACT(WEEK FROM ${created_raw})) * 2)
 #    # -(CASE WHEN EXTRACT(DAYOFWEEK FROM ${created_raw}) = 1 THEN 1 ELSE 0 END)*24.0
 #    # -(CASE WHEN EXTRACT(DAYOFWEEK FROM ${next_agent_response_raw}) = 7 THEN 1 ELSE 0 END))*24.0
 #    # +TIMESTAMP_DIFF(TIME${next_agent_response_raw}), TIME(${created_raw}), hour) ;;
 #  }
 #
 #  dimension: responding_agent_id {
 #    type: number
 #    html: {{ value }} ;;
 #  }
 #
 #  measure: average_response_time {
 #    type: average
 #    sql: ${response_time} ;;
 #    value_format_name: decimal_2
 #    drill_fields: [response_detail*]
 #  }
 #
 #  measure: median_response_time {
 #    type: median
 #    sql: ${response_time} ;;
 #    value_format_name: decimal_2
 #    drill_fields: [response_detail*]
 #  }
 #
 #  set: response_detail {
 #    fields: [id, ticket_id, created_date, response_time, is_agent, users.name, users.email]
 #  }
 #}
