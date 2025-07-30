alter table raw.data_science.ai_sat_score 
add column 
    is_user_disconnect boolean default null,
    is_user_disconnect_reasoning varchar(16777216) default null,
    is_escalated_by_agent boolean default null,
    is_escalated_by_agent_reasoning varchar(16777216) default null;