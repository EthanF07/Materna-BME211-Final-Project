function [UserRiskOutput, UserRiskLevelResults, ClinicalAlerts, DataWarnings] = ...
    main(UserAge, UserSysBP, UserDiaBP, UserBS, UserBodyTemp, UserHeartRate)

    % Constants Here
    Age_Factor = 0.25;
    SysBP_Factor = 0.2;
    DiaBP_Factor = 0.2;
    BS_Factor = 0.25;
    BodyTemp_Factor = 0.05;
    HeartRate_Factor = 0.05;
    
    % Creation of a struct to hold the User's data
    UserData = struct('Age',UserAge,'SystolicBP',UserSysBP,'DiastolicBP',UserDiaBP,'BS',UserBS,'BodyTemp',UserBodyTemp,'HeartRate',UserHeartRate);
    UserFields = fieldnames(UserData);
    
    ErrorStr = "";
    
    % Checks to see if the data types are correct, if so, concat to  
    % ErrorStr the corresponding message.
    for UserIndex = 1:numel(UserFields)
        if isa(UserData.(UserFields{UserIndex}),'double') == false
            ErrorStr = strcat(ErrorStr, "The ", UserFields{UserIndex}, " needs to be a numerical value. ");
        end
    end
    
    if ~isempty(ErrorStr)
        error(ErrorStr)
    end
    
    MaternalHealthRiskData = readtable('Maternal Health Risk Data Set.csv');
    p=table2struct(MaternalHealthRiskData);
    p_fields = fieldnames(p);
    
    % Creation of structs with empty fields to sort data by high risk, mid risk,
    % and low risk.
    HighRiskData = struct(p_fields{1},{},p_fields{2},{},p_fields{3},{},p_fields{4},{},p_fields{5},{},p_fields{6},{},p_fields{7},{});
    MidRiskData = struct(p_fields{1},{},p_fields{2},{},p_fields{3},{},p_fields{4},{},p_fields{5},{},p_fields{6},{},p_fields{7},{});
    LowRiskData = struct(p_fields{1},{},p_fields{2},{},p_fields{3},{},p_fields{4},{},p_fields{5},{},p_fields{6},{},p_fields{7},{});
    
    for DataIndex = 1:numel(p)
        % Compare the character of RiskLevel to the 3 risk levels, and concat
        % them to their respective categorized structs.
        if  strcmp(p(DataIndex).RiskLevel, 'high risk') == true
           HighRiskData = [HighRiskData,p(DataIndex)];
        end
        if  strcmp(p(DataIndex).RiskLevel, 'mid risk') == true
           MidRiskData = [MidRiskData,p(DataIndex)];
        end
        if  strcmp(p(DataIndex).RiskLevel, 'low risk') == true && p(DataIndex).HeartRate ~= 7
           LowRiskData = [LowRiskData,p(DataIndex)];
        end
    end
    
    % Creating empty structs for analyzing the data of high, mid, and low risk
    % patients with min, max, mean and mode for the fields within each stat
    HighRiskAnalysis = struct('Age_Stats',{},'SysBP_Stats',{},'DiaBP_Stats',{},'BS_Stats',{},'BodyTemp_Stats',{},'HeartRate_Stats',{});
    MidRiskAnalysis = struct('Age_Stats',{},'SysBP_Stats',{},'DiaBP_Stats',{},'BS_Stats',{},'BodyTemp_Stats',{},'HeartRate_Stats',{});
    LowRiskAnalysis = struct('Age_Stats',{},'SysBP_Stats',{},'DiaBP_Stats',{},'BS_Stats',{},'BodyTemp_Stats',{},'HeartRate_Stats',{});
    
    AnalysisFieldNames = fieldnames(HighRiskAnalysis);
    
    % Giving proper values for the min, max, mean, and mode fields for each stat
    % used in each high, mid, and low risk analysis structs 
    for AnalysisIndex = 1:numel(AnalysisFieldNames)
        HighRiskAnalysis(1).(AnalysisFieldNames{AnalysisIndex}) = struct( ...
            'min',min([HighRiskData.(p_fields{AnalysisIndex})]), ...
            'max',max([HighRiskData.(p_fields{AnalysisIndex})]), ...
            'mean',mean([HighRiskData.(p_fields{AnalysisIndex})]), ...
            'mode',mode([HighRiskData.(p_fields{AnalysisIndex})]));
        MidRiskAnalysis(1).(AnalysisFieldNames{AnalysisIndex}) = struct( ...
            'min',min([MidRiskData.(p_fields{AnalysisIndex})]), ...
            'max',max([MidRiskData.(p_fields{AnalysisIndex})]), ...
            'mean',mean([MidRiskData.(p_fields{AnalysisIndex})]), ...
            'mode',mode([MidRiskData.(p_fields{AnalysisIndex})]));
        LowRiskAnalysis(1).(AnalysisFieldNames{AnalysisIndex}) = struct( ...
            'min',min([LowRiskData.(p_fields{AnalysisIndex})]), ...
            'max',max([LowRiskData.(p_fields{AnalysisIndex})]), ...
            'mean',mean([LowRiskData.(p_fields{AnalysisIndex})]), ...
            'mode',mode([LowRiskData.(p_fields{AnalysisIndex})]));
    end
    
    % Test struct of User Data
    % UserData = struct('Age',33,'SystolicBP',120,'DiastolicBP',70,'BS',6.8','BodyTemp',98,'HeartRate',76);
    % UserFields = fieldnames(UserData);
    
    % Output struct of user data to be analyzed
    UserRiskOutput = struct( ...
        'Age_Risk',{}, ...
        'SysBP_Risk',{}, ...
        'DiaBP_Risk',{}, ...
        'BS_Risk',{}, ...
        'BodyTemp_Risk',{}, ...
        'HeartRate_Risk',{} ...
        );
    UserRiskOutputFields = fieldnames(UserRiskOutput);
    % Results struct to hold chances of being at a risk level
    UserRiskLevelResults = struct( ...
        'High_Risk', 0, ...
        'Mid_Risk', 0, ...
        'Low_Risk', 0 ...
        );
    
    % DataWarnings string array to be used in the app alert.
    DataWarnings = strings(0,1);
    
    % For loop that iterates through each stat that is analyzed in UserRiskOutput
    for UserIndex = 1:numel(UserRiskOutputFields)
        % Determines the level of risk that the stat being analyzed fits as
        % using AssignRisks
        [riskOutput, DataWarning] = AssignRisks(LowRiskAnalysis,MidRiskAnalysis,HighRiskAnalysis,UserData,UserFields{UserIndex},AnalysisFieldNames{UserIndex});
        disp(riskOutput);
        UserRiskOutput(1).(UserRiskOutputFields{UserIndex}) = riskOutput;
        
        % Switch case which will now start adding up the total risk factor
        % "chances" that are given for each stat into the corresponding risk
        %level that they were assigned as
        switch UserIndex
            case 1
                UserRiskLevelResults.(riskOutput) = UserRiskLevelResults.(riskOutput) + Age_Factor;
            case 2
                UserRiskLevelResults.(riskOutput) = UserRiskLevelResults.(riskOutput) + SysBP_Factor;
            case 3
                UserRiskLevelResults.(riskOutput) = UserRiskLevelResults.(riskOutput) + DiaBP_Factor;
            case 4
                UserRiskLevelResults.(riskOutput) = UserRiskLevelResults.(riskOutput) + BS_Factor;
            case 5
                UserRiskLevelResults.(riskOutput) = UserRiskLevelResults.(riskOutput) + BodyTemp_Factor;
            case 6
                UserRiskLevelResults.(riskOutput) = UserRiskLevelResults.(riskOutput) + HeartRate_Factor;
        end
        if ~isempty(DataWarning)
            DataWarnings(end+1,1) = DataWarning;
        end
    end
    
    % A bunch of conditional checks on whether someone's health puts them at
    % immediate risk, concat a new array of strings indicating for each risk.
    ClinicalAlerts = strings(0,1);
    
    % Check for severe systolic hypertension
    if UserSysBP >= 160
        ClinicalAlerts(end+1,1) = "Severe systolic hypertension warning, hypertension risks.";
    end
    
    % Check for severe diastolic hypertension
    if UserDiaBP >= 110
        ClinicalAlerts(end+1,1) = "Severe diastolic hypertension warning, hypertension risks.";
    end
    
    % Check for severe systolic hypotension
    if UserSysBP >= 90
        ClinicalAlerts(end+1,1) = "Severe systolic hypertension warning, hypertension risks.";
    end
    
    % Check for severe diastolic hypotension
    if UserDiaBP >= 60
        ClinicalAlerts(end+1,1) = "Severe diastolic hypertension warning, hypertension risks.";
    end
    
    % Check for elevated heart rate
    if UserHeartRate >= 100
        ClinicalAlerts(end+1,1) = "Elevated heart rate warning, tachycardia risks.";
    end
    
    % Check for low heart rate
    if UserHeartRate <= 60
        ClinicalAlerts(end+1,1) = "Low heart rate warning, bradycardia risks.";
    end
    
    % Display a message if no alerts are triggered
    if isempty(ClinicalAlerts)
        ClinicalAlerts = "No clinical alerts triggered.";
    end
end
% FITCTREE AND PREDICT IMPLEMENTATION BELOW, CURRENTLY NOT USED

% % Creation of the decision tree (Needs work)
% v1 = fitctree(MaternalHealthRiskData,'RiskLevel');
% view(v1,"Mode","graph");
% TestPredict = predict(v1, TestTable);
% 
% % Bar graph of showing estimates vs predictors, where predictors are the
% % features gathered from diagnostic data
% imp = predictorImportance(v1);
% 
% figure
% bar(imp);
% title("Predictor Importance Estimates");
% ylabel("Estimates");
% xlabel("Predictors");
% h = gca;
% h.XTickLabel = v1.PredictorNames;
% h.XTickLabelRotation = 45;
% h.TickLabelInterpreter = "none";



% NOTES FROM DATA ANALYSIS
% Age mean gets higher with higher risk, no notable min/max
% Sys BP mean and max gets higher with higher risk
% Dia BP mean and max gets higher with higher risk, lower min with lower
% risk
% BS mean and mode spikes from mid to high risk, max spikes from low to mid
% risk, min 
% Body Temp has no significant changes in stats
% Heart Rate mean marginally increases with higher risk, mode changes from
% 70 to 80 for high risk


% PREALLOCATION WIP CODE
% HighRiskElm = 0;
% MidRiskElm = 0;
% LowRiskElm = 0;
% 
% for DataIndex = 1:numel(p)
%     if  strcmp(p(DataIndex).RiskLevel, 'high risk') == true
%         HighRiskElm = HighRiskElm + 1;
%     end
%     if  strcmp(p(DataIndex).RiskLevel, 'mid risk') == true
%         MidRiskElm = MidRiskElm + 1;
%     end
%     if  strcmp(p(DataIndex).RiskLevel, 'low risk') == true && p(DataIndex).HeartRate ~= 7
%         LowRiskElm = LowRiskElm + 1;
%     end
% end
%
% HighRiskData(1:HighRiskElm) = struct();
% 
% for index = 1:numel(p_fields)
%     [HighRiskData(:).(p_fields{index})] = deal(0);
% end