with 

teams_source as (
    select *
    from {{ source('fpl_api', 'fixtures') }}
),




renamed as (
    select 
        -- ids
        cast(id as varchar) as fixture_id,
        cast(code as varchar) as fixture_code,
        cast(event as varchar) as gameweek_id,
        cast(pulse_id as varchar) as pulse_id,
        cast(team_a as varchar) as away_team_id,
        cast(team_h as varchar) as home_team_id,

         -- strings


        --  numerics 
        minutes as minutes_played,
        
        -- booleans
        finished as is_finished,
        finished_provisional as is_finished_provisional,
        provisional_start_time	as is_start_time_provisional,
        started as has_fixture_started,

        -- timestamps
        kickoff_time as kickoff_time_at

        -- structs
        -- stats -- Bunch of fixture stats that need to be parsed
    
    from teams_source
)
    
select * from renamed