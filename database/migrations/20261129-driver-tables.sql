SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID('dbo.Drivers', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[Drivers]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_Drivers] PRIMARY KEY,
		[FullName] nvarchar(120) NOT NULL,
		[Phone] nvarchar(20) NOT NULL,
		[Email] nvarchar(255) NOT NULL,
		[VehicleNumber] nvarchar(20) NOT NULL,
		[VehicleModel] nvarchar(120) NOT NULL,
		[ServiceArea] nvarchar(120) NOT NULL,
		[ScreenId] nvarchar(50) NOT NULL,
		[Status] nvarchar(20) NOT NULL,
		[IsActive] bit NOT NULL,
		[PasswordHash] nvarchar(max) NOT NULL,
		[CreatedBy] nvarchar(255) NULL,
		[CreatedAt] datetime2 NOT NULL,
		[UpdatedAt] datetime2 NULL,
		[LastLoginAt] datetime2 NULL,
		[Address] nvarchar(300) NULL,
		[PreferredLanguage] nvarchar(2) NULL,
		[PhotoBlobName] nvarchar(500) NULL
	);
END;

IF OBJECT_ID('dbo.DriverAssignments', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[DriverAssignments]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_DriverAssignments] PRIMARY KEY,
		[DriverId] uniqueidentifier NOT NULL,
		[AdvertisementId] uniqueidentifier NOT NULL,
		[ScheduledAt] datetime2 NOT NULL,
		[TargetPlays] bigint NOT NULL,
		[RatePerPlay] decimal(18,4) NOT NULL,
		[Status] nvarchar(20) NOT NULL,
		[CreatedAt] datetime2 NOT NULL,
		CONSTRAINT [FK_DriverAssignments_Drivers_DriverId] FOREIGN KEY ([DriverId]) REFERENCES [dbo].[Drivers] ([Id]) ON DELETE NO ACTION,
		CONSTRAINT [FK_DriverAssignments_Advertisements_AdvertisementId] FOREIGN KEY ([AdvertisementId]) REFERENCES [dbo].[Advertisements] ([Id]) ON DELETE NO ACTION
	);
END;

IF OBJECT_ID('dbo.DriverPlaybacks', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[DriverPlaybacks]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_DriverPlaybacks] PRIMARY KEY,
		[AssignmentId] uniqueidentifier NOT NULL,
		[RequestId] uniqueidentifier NOT NULL,
		[Plays] bigint NOT NULL,
		[Amount] decimal(18,4) NOT NULL,
		[PlayedAt] datetime2 NOT NULL,
		CONSTRAINT [FK_DriverPlaybacks_DriverAssignments_AssignmentId] FOREIGN KEY ([AssignmentId]) REFERENCES [dbo].[DriverAssignments] ([Id]) ON DELETE NO ACTION
	);
END;

IF OBJECT_ID('dbo.DriverPayouts', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[DriverPayouts]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_DriverPayouts] PRIMARY KEY,
		[DriverId] uniqueidentifier NOT NULL,
		[TransactionId] nvarchar(100) NOT NULL,
		[Amount] decimal(18,2) NOT NULL,
		[Status] nvarchar(20) NOT NULL,
		[Reference] nvarchar(200) NULL,
		[PeriodStart] datetime2 NOT NULL,
		[PeriodEnd] datetime2 NOT NULL,
		[ScheduledAt] datetime2 NOT NULL,
		[PaidAt] datetime2 NULL,
		[CreatedAt] datetime2 NOT NULL,
		CONSTRAINT [FK_DriverPayouts_Drivers_DriverId] FOREIGN KEY ([DriverId]) REFERENCES [dbo].[Drivers] ([Id]) ON DELETE NO ACTION
	);
END;

IF OBJECT_ID('dbo.DriverNotifications', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[DriverNotifications]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_DriverNotifications] PRIMARY KEY,
		[DriverId] uniqueidentifier NOT NULL,
		[Title] nvarchar(255) NOT NULL,
		[Message] nvarchar(2000) NOT NULL,
		[Type] nvarchar(100) NOT NULL,
		[CreatedAt] datetime2 NOT NULL,
		[IsRead] bit NOT NULL,
		CONSTRAINT [FK_DriverNotifications_Drivers_DriverId] FOREIGN KEY ([DriverId]) REFERENCES [dbo].[Drivers] ([Id]) ON DELETE NO ACTION
	);
END;

IF OBJECT_ID('dbo.DriverIssues', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[DriverIssues]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_DriverIssues] PRIMARY KEY,
		[DriverId] uniqueidentifier NOT NULL,
		[RequestId] uniqueidentifier NOT NULL,
		[AdvertisementId] uniqueidentifier NULL,
		[Category] nvarchar(50) NOT NULL,
		[Description] nvarchar(2000) NOT NULL,
		[Status] nvarchar(20) NOT NULL,
		[Language] nvarchar(2) NOT NULL,
		[ContactMobile] nvarchar(20) NOT NULL,
		[VehicleRegistration] nvarchar(20) NOT NULL,
		[OccurredAt] datetime2 NOT NULL,
		[AttachmentBlobName] nvarchar(500) NULL,
		[AdminResponse] nvarchar(2000) NULL,
		[Confirmed] bit NOT NULL,
		[CreatedAt] datetime2 NOT NULL,
		[UpdatedAt] datetime2 NOT NULL,
		CONSTRAINT [FK_DriverIssues_Drivers_DriverId] FOREIGN KEY ([DriverId]) REFERENCES [dbo].[Drivers] ([Id]) ON DELETE NO ACTION,
		CONSTRAINT [FK_DriverIssues_Advertisements_AdvertisementId] FOREIGN KEY ([AdvertisementId]) REFERENCES [dbo].[Advertisements] ([Id]) ON DELETE NO ACTION
	);
END;

IF OBJECT_ID('dbo.DriverIssueHistory', 'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[DriverIssueHistory]
	(
		[Id] uniqueidentifier NOT NULL CONSTRAINT [PK_DriverIssueHistory] PRIMARY KEY,
		[IssueId] uniqueidentifier NOT NULL,
		[Status] nvarchar(20) NOT NULL,
		[Note] nvarchar(2000) NULL,
		[By] nvarchar(10) NOT NULL,
		[At] datetime2 NOT NULL,
		CONSTRAINT [FK_DriverIssueHistory_DriverIssues_IssueId] FOREIGN KEY ([IssueId]) REFERENCES [dbo].[DriverIssues] ([Id]) ON DELETE CASCADE
	);
END;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Drivers') AND name = 'IX_Drivers_Phone')
	CREATE UNIQUE INDEX [IX_Drivers_Phone] ON [dbo].[Drivers] ([Phone]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Drivers') AND name = 'IX_Drivers_VehicleNumber')
	CREATE UNIQUE INDEX [IX_Drivers_VehicleNumber] ON [dbo].[Drivers] ([VehicleNumber]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Drivers') AND name = 'IX_Drivers_ScreenId')
	CREATE UNIQUE INDEX [IX_Drivers_ScreenId] ON [dbo].[Drivers] ([ScreenId]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DriverAssignments') AND name = 'IX_DriverAssignments_DriverId_AdvertisementId_ScheduledAt')
	CREATE UNIQUE INDEX [IX_DriverAssignments_DriverId_AdvertisementId_ScheduledAt] ON [dbo].[DriverAssignments] ([DriverId], [AdvertisementId], [ScheduledAt]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DriverPlaybacks') AND name = 'IX_DriverPlaybacks_RequestId')
	CREATE UNIQUE INDEX [IX_DriverPlaybacks_RequestId] ON [dbo].[DriverPlaybacks] ([RequestId]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DriverPlaybacks') AND name = 'IX_DriverPlaybacks_PlayedAt')
	CREATE INDEX [IX_DriverPlaybacks_PlayedAt] ON [dbo].[DriverPlaybacks] ([PlayedAt]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DriverPayouts') AND name = 'IX_DriverPayouts_TransactionId')
	CREATE UNIQUE INDEX [IX_DriverPayouts_TransactionId] ON [dbo].[DriverPayouts] ([TransactionId]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DriverNotifications') AND name = 'IX_DriverNotifications_DriverId_CreatedAt')
	CREATE INDEX [IX_DriverNotifications_DriverId_CreatedAt] ON [dbo].[DriverNotifications] ([DriverId], [CreatedAt]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DriverIssues') AND name = 'IX_DriverIssues_DriverId_RequestId')
	CREATE UNIQUE INDEX [IX_DriverIssues_DriverId_RequestId] ON [dbo].[DriverIssues] ([DriverId], [RequestId]);

COMMIT TRANSACTION;
