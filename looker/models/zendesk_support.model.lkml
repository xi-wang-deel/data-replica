connection: "snowflake_analytics"

#datagroup: zendesk_default_datagroup {
# sql_trigger: SELECT MAX(id) FROM etl_log;;
#  max_cache_age: "1 hour"
#}

#persist_with: zendesk_default_datagroup



# include all the views
#include: "*.view"
#include: "*.dashboard"
include: "../views/zendesk/*.explore"

include: "../views/zendesk/*.view"
include: "../views/zendesk/tickets.view"
include: "../views/zendesk/ticket_comment_response_times.view.lkml"
#include: "../views/zendesk/*.model"
include: "../views/zendesk/*.dashboard"
include: "../views/zendesk/tickets.explore"
include: "../views/zendesk/agent.explore"
include: "../views/zendesk/ticket_comment_response_times.explore"
include: "../views/zendesk/chat_loads/zd_chatloads_per_active.view.lkml"
