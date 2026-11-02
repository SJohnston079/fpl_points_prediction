WITH 

bootstrap_static_elements AS (
    SELECT unnest(elements, max_depth := 2)
    FROM {{ source('fpl_api', 'bootstrap_static') }}
),

renamed AS (
    SELECT 
        -- Identification Variables
        CAST(id AS VARCHAR) AS player_id,
        CAST(code AS VARCHAR) AS player_code, -- I believe this is the more stable identifier
        CAST(opta_code AS VARCHAR) AS opta_code,
        has_temporary_code,
        first_name,
        second_name,
        web_name,
        known_name,
        CAST(region AS VARCHAR) AS country_id, -- Need to figure out how this relates (May be an older version of ISO countries list + british constituent countries in alphabetical order)
        birth_date,
        CAST(element_type AS VARCHAR) as player_position_id, -- Player position (I think)
        squad_number,

        -- Team Information
        CAST(team AS VARCHAR) AS team_id,
        CAST(team_code AS VARCHAR) as team_code,
        team_join_date,

        -- Price Information
        now_cost AS now_price,
        now_cost_rank AS now_price_rank,
        now_cost_rank_type AS now_price_rank_by_position,
        cost_change_event AS price_change_gameweek,
        cost_change_event_fall AS price_change_gameweek_fall,
        cost_change_start AS price_change_total,
        cost_change_start_fall AS price_change_total_fall,
        price_change_percent,
        price_change_hourly_rate,
        -- price_change_projections, -- a struct (Needs either its own table, or to be dropped)
        price_change_locked_until AS price_change_unlocked_at,
        price_change_calibrating AS is_price_change_calibrating,

        -- Transfers Information
        transfers_in AS transfers_in_total,
        transfers_in_event AS transfers_in_gameweek, 
        transfers_out AS transfers_out_total,
        transfers_out_event AS transfers_out_gameweek,
        can_transact AS is_transferable,
        can_select AS is_selectable,
        selected_rank,
        selected_rank_type AS selected_rank_by_position,
        selected_by_percent,

        -- Points
        event_points AS points_gameweek,
        total_points AS points_total,
        bonus as bonus_points,
        bps AS bonus_points_system_score,
        CAST(points_per_game AS DOUBLE PRECISION) AS points_per_game,
        points_per_game_rank,
        points_per_game_rank_type AS points_per_game_rank_by_position,
        
        -- Expected Points (Internal)
        CAST(ep_next AS DOUBLE PRECISION) AS expected_points_next_gameweek,
        CAST(ep_this AS DOUBLE PRECISION) AS expected_points_gameweek,

        -- Form
        CAST(form AS DOUBLE PRECISION) AS form,
        form_rank,
        form_rank_type AS form_rank_by_position,
        CAST(value_form AS DOUBLE PRECISION) AS value_form ,
        CAST(value_season AS DOUBLE PRECISION) AS value_season,


        -- Dreamteam Information
        in_dreamteam AS is_dreamteam_member_gameweek,
        dreamteam_count AS dreamteam_count_total,
        
        -- Availability Information
        status AS availability_status,
        news,
        news_added AS news_added_at, -- HAS NO TIMEZONE (MUST FIGURE THIS OUT)
        -- scout_risks, -- IS A LIST (NEED TO LOOK INTO THIS MORE)
        scout_news_link,
        chance_of_playing_next_round AS chance_of_playing_next_gameweek,
        chance_of_playing_this_round AS chance_of_playing_gameweek,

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
        CAST(expected_goals AS DOUBLE PRECISION) AS expected_goals,
        CAST(expected_assists AS DOUBLE PRECISION) AS expected_assists,
        CAST(expected_goal_involvements AS DOUBLE PRECISION) AS expected_goal_involvements,
        CAST(expected_goals_conceded AS DOUBLE PRECISION) AS expected_goals_conceded,

        -- Set Piece Information 
        corners_and_indirect_freekicks_order,
        --corners_and_indirect_freekicks_text, -- Is currently 100% empty strings
        direct_freekicks_order,
        --direct_freekicks_text, -- Is currently 100% empty strings
        penalties_order,
        --penalties_text, -- Is currently 100% empty strings

        -- Advanced Features
        CAST(influence AS DOUBLE PRECISION) AS influence,
        CAST(creativity AS DOUBLE PRECISION) AS creativity,
        CAST(threat AS DOUBLE PRECISION) AS threat,
        CAST(ict_index AS DOUBLE PRECISION) AS ict_index,
        influence_rank,
        influence_rank_type AS influence_rank_by_position,
        creativity_rank,
        creativity_rank_type AS creativity_rank_by_position,
        threat_rank,
        threat_rank_type AS threat_rank_by_position,
        ict_index_rank,
        ict_index_rank_type AS ict_index_rank_by_position,
        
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
        removed AS is_removed,
        special as is_special, -- No idea what this means (Currently no players with "special" = True)
        
    from bootstrap_static_elements
)
    
select * from renamed


