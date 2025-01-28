-- Add the new column to the table.
alter table raw.api.t_getsentify_evaluations add column if not exists completed_evaluation_status varchar  -- noqa