class TaskStatisticsService
  def initialize(user)
    @user = user
  end

  def call
    tasks = @user.tasks

    total     = tasks.count
    completed = tasks.completed.count
    pending   = tasks.pending.count
    overdue   = tasks.pending.where("due_date < ?", Time.current).count

    {
      total_tasks: total,
      completed_tasks: completed,
      pending_tasks: pending,
      overdue_tasks: overdue
    }
  end
end
