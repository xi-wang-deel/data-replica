alter table transformation.deel_public.custom_fields_snapshot rename column "values" to field_values;
alter table transformation.deel_public.eor_payrolls_snapshot rename column "start" to start_at;
alter table transformation.deel_public.eor_payrolls_snapshot rename column end to ends_at;
alter table transformation.deel_public.eor_payslips_snapshot rename column "from" to from_date;
alter table transformation.deel_public.eor_payslips_snapshot rename column "to" to to_date;