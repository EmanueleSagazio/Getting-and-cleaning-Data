GettingandCleaningdata <- unzip("getdata_projectfiles_UCI HAR Dataset.zip")

X_train <- read.table("./UCI HAR Dataset/train/X_train.txt")
y_train <- read.table("./UCI HAR Dataset/train/y_train.txt")
subject_train <- read.table("./UCI HAR Dataset/train/subject_train.txt")
X_test <- read.table("./UCI HAR Dataset/test/X_test.txt")
y_test <- read.table("./UCI HAR Dataset/test/y_test.txt")
subject_test <- read.table("./UCI HAR Dataset/test/subject_test.txt")

train_data <- cbind(subject_train, y_train, X_train)
test_data <- cbind(subject_test, y_test, X_test)
full_dataset <- rbind(train_data, test_data)

features <- read.table("./UCI HAR Dataset/features.txt",col.names = c("n","functions"))
feature_names <- features$functions
required_names <- feature_names[required_features_indices]
required_columns <- c(1, 2, which(required_features_indices) + 2)
mean_std_data <- full_dataset[, required_columns]
colnames(mean_std_data) <- c("Subject", "Activity", as.character(required_names))

cleaned_names <- required_names
cleaned_names <- gsub("^t", "Time", cleaned_names)
cleaned_names <- gsub("^f", "Frequency", cleaned_names)
cleaned_names <- gsub("Acc", "Accelerometer", cleaned_names)
cleaned_names <- gsub("Gyro", "Gyroscope", cleaned_names)
cleaned_names <- gsub("Mag", "Magnitude", cleaned_names)
cleaned_names <- gsub("BodyBody", "Body", cleaned_names)
cleaned_names <- gsub("mean\\(\\)", "Mean", cleaned_names)
cleaned_names <- gsub("std\\(\\)", "StandardDeviation", cleaned_names)
cleaned_names <- gsub("-", "", cleaned_names)
cleaned_names <- gsub("mean", "Mean", cleaned_names)
cleaned_names <- gsub("std", "StandardDeviation", cleaned_names)
colnames(mean_std_data) <- c("Subject", "Activity", cleaned_names)

activity_labels <- read.table("./UCI HAR Dataset/activity_labels.txt", 
                              col.names = c("Activity", "ActivityName"))
tidy_data <- as_tibble(mean_std_data)
tidy_data <- merge(tidy_data, activity_labels, by = "Activity", sort = FALSE)
tidy_data <- tidy_data %>%
  select(Subject, ActivityName, everything(), -Activity)

final_tidy_dataset <- tidy_data %>%
  group_by(Subject, ActivityName) %>%
  summarise(across(where(is.numeric), mean), .groups = 'drop')

measurement_cols <- names(final_tidy_dataset)[3:ncol(final_tidy_dataset)]
new_names <- paste0("AverageOf_", measurement_cols)
names(final_tidy_dataset)[3:ncol(final_tidy_dataset)] <- new_names

write.table(final_tidy_dataset, "final_tidy_data_set.txt", row.name=FALSE)
