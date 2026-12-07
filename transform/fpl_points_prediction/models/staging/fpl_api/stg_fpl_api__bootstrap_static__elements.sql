with 

bootstrap_static_elements as (
    select unnest(elements, max_depth := 2)
    from {{ source('fpl_api', 'bootstrap_static') }}
),

renamed as (
    select 
        -- Identification Variables
        cast(id as varchar) as player_id,
        cast(code as varchar) as player_code, -- I believe this is the more stable identifier
        cast(opta_code as varchar) as opta_code,
        has_temporary_code,
        first_name,
        second_name,
        web_name,
        known_name,
        cast(region as varchar) as country_id, -- Need to figure out how this relates (May be an older version of ISO countries list + british constituent countries in alphabetical order)
        birth_date,
        cast(element_type as varchar) as player_position_id, -- Player position (I think)
        squad_number,

        -- Team Information
        cast(team as varchar) as team_id,
        cast(team_code as varchar) as team_code,
        team_join_date,

        -- Price Information
        now_cost as now_price,
        now_cost_rank as now_price_rank,
        now_cost_rank_type as now_price_rank_by_position,
        cost_change_event as price_change_gameweek,
        cost_change_event_fall as price_change_gameweek_fall,
        cost_change_start as price_change_total,
        cost_change_start_fall as price_change_total_fall,
        price_change_percent,
        price_change_hourly_rate,
        -- price_change_projections, -- a struct (Needs either its own table, or to be dropped)
        price_change_locked_until as price_change_unlocked_at,
        price_change_calibrating as is_price_change_calibrating,

        -- Transfers Information
        transfers_in as transfers_in_total,
        transfers_in_event as transfers_in_gameweek, 
        transfers_out as transfers_out_total,
        transfers_out_event as transfers_out_gameweek,
        can_transact as is_transferable,
        can_select as is_selectable,
        selected_rank,
        selected_rank_type as selected_rank_by_position,
        selected_by_percent,

        -- Points
        event_points as points_gameweek,
        total_points as points_total,
        bonus as bonus_points,
        bps as bonus_points_system_score,
        cast(points_per_game as double precision) as points_per_game,
        points_per_game_rank,
        points_per_game_rank_type as points_per_game_rank_by_position,
        
        -- Expected Points (Internal)
        cast(ep_next as double precision) as expected_points_next_gameweek,
        cast(ep_this as double precision) as expected_points_gameweek,

        -- Form
        cast(form as double precision) as form,
        form_rank,
        form_rank_type as form_rank_by_position,
        cast(value_form as double precision) as value_form ,
        cast(value_season as double precision) as value_season,


        -- Dreamteam Information
        in_dreamteam as is_dreamteam_member_gameweek,
        dreamteam_count as dreamteam_count_total,
        
        -- Availability Information
        status as availability_status,
        news,
        news_added as news_added_at, -- HAS NO TIMEZONE (MUST FIGURE THIS OUT)
        -- scout_risks, -- IS A LIST (NEED TO LOOK INTO THIS MORE)
        scout_news_link,
        chance_of_playing_next_round as chance_of_playing_next_gameweek,
        chance_of_playing_this_round as chance_of_playing_gameweek,

        -- Aggregated Match Statistics
        minutes,
        goals_scored,
        assists,
        clean_sheets,
        goals_conceded,
        own_goals,
        penalties_saved,
        penalties_missed,
        yellow_cards,
        red_cards,
        saves,
        clearances_blocks_interceptions,
        recoveries,
        tackles,
        defensive_contribution,
        starts,
        
        -- Aggregated Expected Statistics
        cast(expected_goals as double precision) as expected_goals,
        cast(expected_assists as double precision) as expected_assists,
        cast(expected_goal_involvements as double precision) as expected_goal_involvements,
        cast(expected_goals_conceded as double precision) as expected_goals_conceded,

        -- Set Piece Information 
        corners_and_indirect_freekicks_order,
        --corners_and_indirect_freekicks_text, -- Is currently 100% empty strings
        direct_freekicks_order,
        --direct_freekicks_text, -- Is currently 100% empty strings
        penalties_order,
        --penalties_text, -- Is currently 100% empty strings

        -- Advanced Features
        cast(influence as double precision) as influence,
        cast(creativity as double precision) as creativity,
        cast(threat as double precision) as threat,
        cast(ict_index as double precision) as ict_index,
        influence_rank,
        influence_rank_type as influence_rank_by_position,
        creativity_rank,
        creativity_rank_type as creativity_rank_by_position,
        threat_rank,
        threat_rank_type as threat_rank_by_position,
        ict_index_rank,
        ict_index_rank_type as ict_index_rank_by_position,
        
        -- Per 90 Game Statistics
        expected_goals_per_90,
        saves_per_90,
        expected_assists_per_90,
        expected_goal_involvements_per_90,
        expected_goals_conceded_per_90,
        goals_conceded_per_90,
        starts_per_90,
        clean_sheets_per_90,
        defensive_contribution_per_90,

        -- Other Columns
        --photo, -- useless column (is just a jpg file (eg 154561.jpg))
        removed as is_removed,
        special as is_special, -- No idea what this means (Currently no players with "special" = True)
        
    from bootstrap_static_elements
)
    
select * from renamed


