function [riskCategory, dataWarning] = AssignRisks(LowRiskAnalysis, MidRiskAnalysis, HighRiskAnalysis, UserData, StatChecked, StatAnalysis)
% Its a game where you go from the high end, go to a low end, then go
    % in the middle, and then in the middle of the end and previous middle to see
    % where it lies. (A game of higher or lower)
    % - If you fit a threshold for low risk, (lie within 20% difference of mean) 
    %   analyze how many matches you have with the low risk data, 
    %   - If its good enough fit (like >50% data match) then fit as low risk
    %    with a factor multiplier. (*NEEDS TO BE IMPLEMENTED LATER ON)
    % - If its fitting for multiple thresholds of risk levels, then
    % reiterate over stricter ranges. 
    % - % Difference formula: (|X-Y|/((X+Y)/2))*100%

    % Initialize classification variables
    RangePercent = 100;
    riskCategory = '';
    dataWarning = strings(0,1);
    check = true;

    % Iteration counter to prevent an infinite loop
    Iteration = 0;
    MaxIterations = 10000;

    % Calculate percentage differences using the percent difference formula
    % on the means of the stat analyzed for each risk level and the
    % inputted user data
    LowDifference = abs(UserData.(StatChecked) - ...
        LowRiskAnalysis.(StatAnalysis).mean) / ...
        ((UserData.(StatChecked) + ...
        LowRiskAnalysis.(StatAnalysis).mean)/2) * 100;

    MidDifference = abs(UserData.(StatChecked) - ...
        MidRiskAnalysis.(StatAnalysis).mean) / ...
        ((UserData.(StatChecked) + ...
        MidRiskAnalysis.(StatAnalysis).mean)/2) * 100;

    HighDifference = abs(UserData.(StatChecked) - ...
        HighRiskAnalysis.(StatAnalysis).mean) / ...
        ((UserData.(StatChecked) + ...
        HighRiskAnalysis.(StatAnalysis).mean)/2) * 100;

    Differences = [LowDifference, MidDifference, HighDifference];

    % Check that percentage differences are valid
    if any(~isfinite(Differences))
        error('Invalid percentage difference.');
    end

    while check == true
        Iteration = Iteration + 1;
        if strcmp(StatChecked, 'SystolicBP') || strcmp(StatChecked, 'DiastolicBP')
            % Conditional to make the threshold for checking SystolicBP and
            % DiastolicBP be raised by 20 due to how normal BP means were
            % labeled as high risk.
            LowDifference = abs(UserData.(StatChecked) - ...
            (LowRiskAnalysis.(StatAnalysis).mean + 20)) / ...
            (UserData.(StatChecked) + ...
            ((LowRiskAnalysis.(StatAnalysis).mean + 20))/2) * 100;
    
            MidDifference = abs(UserData.(StatChecked) - ...
            (MidRiskAnalysis.(StatAnalysis).mean + 20)) / ...
            (UserData.(StatChecked) + ...
            ((MidRiskAnalysis.(StatAnalysis).mean + 20))/2) * 100;
    
            HighDifference = abs(UserData.(StatChecked) - ...
            (HighRiskAnalysis.(StatAnalysis).mean + 20)) / ...
            (UserData.(StatChecked) + ...
            ((HighRiskAnalysis.(StatAnalysis).mean + 20))/2) * 100;
        end

        % Check whether the lpw-risk % difference fits under the threshold
        if LowDifference < RangePercent
            riskCategory = cat(2, riskCategory, 'Low_Risk');
        end

        % Check whether the mid-risk % difference fits under the threshold
        if MidDifference < RangePercent
            riskCategory = cat(2, riskCategory, 'Mid_Risk');
        end

        % Check whether the high-risk % difference fits under the threshold
        if HighDifference < RangePercent
            riskCategory = cat(2, riskCategory, 'High_Risk');
        end

        % Failsafe where no category matches
        % or the maximum number of iterations is reached
        if isempty(riskCategory) || Iteration >= MaxIterations
            RiskCategories = {'Low_Risk', 'Mid_Risk', 'High_Risk'};

            % These two lines of code could honestly replace the entire
            % algorithm entirely lol.
            RiskIndex = find(Differences == min(Differences), ...
                1, 'last');
            riskCategory = RiskCategories{RiskIndex};
        end

        % Check whether only one risk category matches and include any
        % warnings with data falling out of bounds for being at risk of
        % inaccurate predictions.
        switch riskCategory
            case 'Low_Risk'
                check = false;
                disp("Range percent: " + RangePercent)
                if UserData.(StatChecked) > LowRiskAnalysis.(StatAnalysis).max
                    dataWarning = "Warning: " + StatChecked + " is above the low-risk dataset maximum.";
                elseif UserData.(StatChecked) < LowRiskAnalysis.(StatAnalysis).min
                    dataWarning = "Warning: " + StatChecked + " is below the low-risk dataset minimum.";
                end
            case 'Mid_Risk'
                check = false;
                disp("Range percent: " + RangePercent)
                if UserData.(StatChecked) > MidRiskAnalysis.(StatAnalysis).max
                    dataWarning = "Warning: " + StatChecked + " is above the mid-risk dataset maximum.";
                elseif UserData.(StatChecked) < MidRiskAnalysis.(StatAnalysis).min
                    dataWarning = disp("Warning: " + StatChecked + " is below the mid-risk dataset minimum.");
                end
            case 'High_Risk'
                check = false;
                disp("Range percent: " + RangePercent)
                if UserData.(StatChecked) > HighRiskAnalysis.(StatAnalysis).max
                    dataWarning = "Warning: " + StatChecked + " is above the high-risk dataset maximum.";
                elseif UserData.(StatChecked) < HighRiskAnalysis.(StatAnalysis).min
                    dataWarning = "Warning: " + StatChecked + " is below the high-risk dataset minimum.";
                end
            otherwise
                % Reset the risk category and tighten the threshold
                riskCategory = '';
                RangePercent = 0.99 * RangePercent;
        end
    end
end