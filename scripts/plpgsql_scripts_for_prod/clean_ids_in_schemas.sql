create or replace procedure clean_ids_in_schemas() language plpgsql AS $$
declare
    del_record record;
    del_statement text;
begin
    for del_record in (select schemaname, tablename from pg_tables where schemaname in ('schema1', 'schema2', 'schema3'))
    loop
        begin
            del_statement = 'delete from "'|| del_record.schemaname ||'"."'|| del_record.tablename ||'" where id > 0;';
            raise info 'Executing: %', del_statement;
            execute del_statement;
            exception
                when sqlstate '42703' then raise notice 'Warning! No id column in table: %.%', del_record.schemaname, del_record.tablename;
                when others then raise notice 'Statement failed: %', del_statement;
        end;
    end loop;
end;
$$