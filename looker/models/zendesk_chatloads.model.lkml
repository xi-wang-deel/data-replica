connection: "snowflake_analytics"

include: "../views/zendesk/chat_loads/chatloads_30days.view.lkml"
include: "../views/zendesk/chat_loads/chatloads_home_team_percontract.view.lkml"
include: "../views/zendesk/chat_loads/chatloads_monthly.view.lkml"
include: "../views/zendesk/chat_loads/chatloads_payments_peruser.view.lkml"
include: "../views/zendesk/chat_loads/chatloads_per_active_contract.view.lkml"
include: "../views/zendesk/chat_loads/zd_chatloads_per_active.view.lkml"
include: "../views/zendesk/chat_loads/zd_cx_root_cause_aggregation.view.lkml"
include: "../views/zendesk/tickets.view.lkml"
include: "../views/zendesk/groups.view.lkml"
include: "../views/zendesk/tickets_field_history.view.lkml"
include: "../views/zendesk/*.view"


explore: chatloads_30days {}
explore: chatloads_home_team_percontract {}
explore: chatloads_monthly {}
explore: chatloads_payments_peruser {}
explore: chatloads_per_active_contract {}
explore: zd_chatloads_per_active {}
explore: zd_cx_root_cause_aggregation {}
