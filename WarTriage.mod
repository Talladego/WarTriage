<?xml version="1.0" encoding="UTF-8"?>
<ModuleFile xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
	<UiMod name="WarTriage" version="3.11" date="22/12/2026" >
		<Author name="Talladego" email="" />
		<Description text="WarTriage" />
		<VersionSettings gameVersion="1.4.8" windowsVersion="1.0" savedVariablesVersion="2.0" />

		<Dependencies>
			<Dependency name="EA_ActionBars" />
			<Dependency name="EASystem_Utils" />
			<Dependency name="EASystem_TargetInfo" />
			<Dependency name="EASystem_WindowUtils" />
			<Dependency name="EATemplate_DefaultWindowSkin" />
			<Dependency name="EA_SettingsWindow" />
			<Dependency name="LibSlash" />
		</Dependencies>

		<Files>
			<File name="WarTriageConfig.xml" />
			<File name="WarTriage.lua" />
		</Files>

		<SavedVariables>
			<SavedVariable name="WarTriage.Settings" />
		</SavedVariables>

		<OnInitialize>
			<CallFunction name="WarTriage.Initialize" />
			<CreateWindow name="WarTriageConfig" show="false" />
		</OnInitialize>

		<OnUpdate>
			<CallFunction name="WarTriage.OnUpdate" />
		</OnUpdate>

		<OnShutdown>
			<CallFunction name="WarTriage.OnShutdown" />
		</OnShutdown>
	</UiMod>
</ModuleFile>
