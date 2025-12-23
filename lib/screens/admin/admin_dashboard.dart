import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/responsive_layout.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../auth/login_screen.dart';
import 'tasks/admin_tasks_screen.dart';
import 'members/admin_members_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    await Future.wait([
      taskProvider.loadAllTasks(),
      userProvider.loadAllUsers(),
    ]);
  }

  void _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();

    if (mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // ✅ Use screen width to decide between mobile/tablet/desktop layouts
        if (constraints.maxWidth < 600) {
          return _buildMobileLayout(authProvider);
        } else if (constraints.maxWidth < 1024) {
          return _buildTabletLayout(authProvider);
        } else {
          return _buildDesktopLayout(authProvider);
        }
      },
    );
  }

  /// ---------------- Mobile Layout ----------------
  Widget _buildMobileLayout(AuthProvider authProvider) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 20),
                    const SizedBox(width: 8),
                    Text(authProvider.user?.name ?? 'Admin'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.account_circle, size: 32),
            ),
          ),
        ],
      ),
      body: _selectedIndex == 0
          ? _buildDashboardHome()
          : _selectedIndex == 1
          ? const AdminTasksScreen()
          : const AdminMembersScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4ADE80),
        unselectedItemColor: const Color(0xFF6B7280),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Members'),
        ],
      ),
    );
  }

  /// ---------------- Tablet Layout ----------------
  Widget _buildTabletLayout(AuthProvider authProvider) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            labelType: NavigationRailLabelType.all,
            backgroundColor: Colors.grey[50],
            selectedIconTheme: const IconThemeData(color: Color(0xFF4ADE80)),
            selectedLabelTextStyle: const TextStyle(color: Color(0xFF4ADE80)),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.task),
                label: Text('Tasks'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.people),
                label: Text('Members'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: Column(
              children: [
                AppBar(
                  title: Text(_getPageTitle()),
                  automaticallyImplyLeading: false,
                  actions: [
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'logout') {
                          _logout();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'profile',
                          child: Row(
                            children: [
                              const Icon(Icons.person, size: 20),
                              const SizedBox(width: 8),
                              Text(authProvider.user?.name ?? 'Admin'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'logout',
                          child: Row(
                            children: [
                              Icon(Icons.logout, size: 20),
                              SizedBox(width: 8),
                              Text('Logout'),
                            ],
                          ),
                        ),
                      ],
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(Icons.account_circle, size: 32),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: _selectedIndex == 0
                      ? _buildDashboardHome()
                      : _selectedIndex == 1
                      ? const AdminTasksScreen()
                      : const AdminMembersScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- Desktop Layout ----------------
  Widget _buildDesktopLayout(AuthProvider authProvider) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 280,
            color: Colors.grey[50],
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ADE80),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.task_alt,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Task Manager',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildNavItem(Icons.dashboard, 'Dashboard', 0),
                      _buildNavItem(Icons.task, 'Tasks', 1),
                      _buildNavItem(Icons.people, 'Members', 2),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF4ADE80),
                        child: Text(
                          (authProvider.user?.name ?? 'A')[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authProvider.user?.name ?? 'Admin',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              authProvider.user?.email ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        tooltip: 'Logout',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        _getPageTitle(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _selectedIndex == 0
                      ? _buildDashboardHome()
                      : _selectedIndex == 1
                      ? const AdminTasksScreen()
                      : const AdminMembersScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- Helper Widgets ----------------
  Widget _buildNavItem(IconData icon, String title, int index) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF4ADE80) : Colors.grey[600],
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF4ADE80) : Colors.grey[800],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        selectedTileColor: const Color(0xFF4ADE80).withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onTap: () => setState(() => _selectedIndex = index),
      ),
    );
  }

  String _getPageTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Tasks';
      case 2:
        return 'Members';
      default:
        return 'Dashboard';
    }
  }

  Widget _buildDashboardHome() {
    return Consumer2<TaskProvider, UserProvider>(
      builder: (context, taskProvider, userProvider, child) {
        final pendingTasks = taskProvider.getTasksByStatus('pending');
        final inProgressTasks = taskProvider.getTasksByStatus('in progress');
        final completedTasks = taskProvider.getTasksByStatus('completed');
        final activeMembers = userProvider.activeMembers;

        return RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: ResponsiveHelper.getScreenPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!ResponsiveHelper.isDesktop(context)) ...[
                  Text(
                    'Welcome back!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Here\'s what\'s happening with your team today.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                ResponsiveGrid(
                  children: [
                    _buildStatCard(
                      'Total Tasks',
                      taskProvider.tasks.length.toString(),
                      Icons.task_alt,
                      const Color(0xFF4ADE80),
                    ),
                    _buildStatCard(
                      'Active Members',
                      activeMembers.length.toString(),
                      Icons.people,
                      const Color(0xFF3B82F6),
                    ),
                    _buildStatCard(
                      'Pending',
                      pendingTasks.length.toString(),
                      Icons.pending,
                      const Color(0xFFF97316),
                    ),
                    _buildStatCard(
                      'Completed',
                      completedTasks.length.toString(),
                      Icons.check_circle,
                      const Color(0xFF4ADE80),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Tasks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selectedIndex = 1),
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (taskProvider.tasks.isEmpty)
                  _buildEmptyState(
                    'No tasks yet',
                    'Create your first task to get started',
                  )
                else
                  ...taskProvider.tasks
                      .take(3)
                      .map((task) => _buildTaskCard(task)),

                const SizedBox(height: 32),

                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ResponsiveLayout(
                  mobile: Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          'Create Task',
                          Icons.add_task,
                          const Color(0xFF4ADE80),
                          () => setState(() => _selectedIndex = 1),
                          5,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionCard(
                          'Add Member',
                          Icons.person_add,
                          const Color(0xFF3B82F6),
                          () => setState(() => _selectedIndex = 2),
                          5,
                        ),
                      ),
                    ],
                  ),
                  tablet: Row(
                    children: [
                      SizedBox(
                        width: ResponsiveHelper.getCardWidth(context),
                        child: _buildActionCard(
                          'Create Task',
                          Icons.add_task,
                          const Color(0xFF4ADE80),
                          () => setState(() => _selectedIndex = 1),
                          7,
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: ResponsiveHelper.getCardWidth(context),
                        child: _buildActionCard(
                          'Add Member',
                          Icons.person_add,
                          const Color(0xFF3B82F6),
                          () => setState(() => _selectedIndex = 2),
                          7,
                        ),
                      ),
                    ],
                  ),
                  desktop: Row(
                    children: [
                      SizedBox(
                        width: 300,
                        child: _buildActionCard(
                          'Create Task',
                          Icons.add_task,
                          const Color(0xFF4ADE80),
                          () => setState(() => _selectedIndex = 1),
                          16,
                        ),
                      ),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 300,
                        child: _buildActionCard(
                          'Add Member',
                          Icons.person_add,
                          const Color(0xFF3B82F6),
                          () => setState(() => _selectedIndex = 2),
                          16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: task.statusColor,
            shape: BoxShape.circle,
          ),
        ),
        title: Text(task.title),
        subtitle: Text(
          task.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: task.deadline != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Icon(Icons.schedule, size: 16),
                  Text(
                    '${task.deadline!.day}/${task.deadline!.month}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
    double pedding,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(pedding),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
