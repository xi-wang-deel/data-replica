update transformation.dbt_playvox.playvox_evaluations_answers
set
    answer_id = nullif(answer_id, ''),
    answer_key = md5(cast(coalesce(cast(answer_id as
                        varchar
                    ), '') || '-' || coalesce(cast(evaluation_id as
                        varchar
                    ), '') || '-' || coalesce(cast(section_id as
                        varchar
                    ), '') || '-' || coalesce(cast(question_id as
                        varchar
                    ), '') as
                        varchar
                    ))