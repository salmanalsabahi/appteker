class DatabaseConstants {
  static const int schemaVersion = 2;
  static const String databaseName = 'aheeapp.db';

  // Tables
  static const String tablePatients = 'patients';
  static const String tableTreatmentPlans = 'treatment_plans';
  static const String tableTreatments = 'treatments';

  // Common Columns
  static const String colId = 'id';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';
  static const String colNotes = 'notes';

  // Patients Columns
  static const String colFullName = 'full_name';
  static const String colPhone = 'phone';
  static const String colGender = 'gender';
  static const String colDateOfBirth = 'date_of_birth';
  static const String colAddress = 'address';

  // TreatmentPlans Columns
  static const String colPatientId = 'patient_id';
  static const String colTitle = 'title';
  static const String colDescription = 'description';
  static const String colPlanStartDate = 'start_date';
  static const String colPlanEndDate = 'end_date';

  // Treatments Columns
  static const String colPlanId = 'plan_id';
  static const String colName = 'name';
  static const String colDosage = 'dosage';
  static const String colFrequency = 'frequency';
  static const String colTreatmentStartDate = 'start_date';
  static const String colDuration = 'duration';
  static const String colDurationUnit = 'duration_unit';
  static const String colStatus = 'status';
  static const String colLastDispensedAt = 'last_dispensed_at';
}
