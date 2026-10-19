WITH 

teams_source as (
    SELECT unnest(teams, recursive := true)
    FROM {{ source('fpl_api', 'bootstrap_static') }}
),

renamed as (
    select *
    from teams_source
)
    
select * from renamed