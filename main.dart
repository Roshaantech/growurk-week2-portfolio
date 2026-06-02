import 'package:flutter/material.dart';

// Simple Auth State without extra packages
class AuthState {
  static bool isLoggedIn = false;
  static void login() => isLoggedIn = true;
  static void logout() => isLoggedIn = false;
}

class Project {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;

  const Project({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
  });
}

final List<Project> mockProjects = List.generate(
  6,
  (index) => Project(
    id: '${index + 1}',
    title: 'Project ${index + 1}',
    subtitle: 'Flutter • Firebase • Architecture',
    description: 'This is a premium high-grade development module built securely using Flutter architecture pipelines and adaptive layout blueprints.',
    imageUrl: 'https://picsum.photos/id/${index + 15}/600/400',
  ),
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Roshaan Portfolio',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F766E),
        brightness: Brightness.dark,
      ),
      home: const MainShellScaffold(),
    );
  }
}

class MainShellScaffold extends StatefulWidget {
  const MainShellScaffold({super.key});

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  int _selectedIndex = 0;

  // Screens list for navigation
  final List<Widget> _pages = [
    const PortfolioHomePage(),
    const ProjectsResponsivePage(),
    const ContactPage(),
    const AdminPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          // Guard redirect check for Admin tab
          if (index == 3 && !AuthState.isLoggedIn) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LoginPage(onLoginSuccess: () {
                setState(() {
                  _selectedIndex = 3;
                });
              })),
            );
          } else {
            setState(() {
              _selectedIndex = index;
            });
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person), label: 'Sliver Home'),
          NavigationDestination(icon: Icon(Icons.layers), label: 'Responsive'),
          NavigationDestination(icon: Icon(Icons.email), label: 'Contact Form'),
          NavigationDestination(icon: Icon(Icons.lock), label: 'Guard Admin'),
        ],
      ),
    );
  }
}

class PortfolioHomePage extends StatelessWidget {
  const PortfolioHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final skills = ['Flutter', 'Dart', 'GoRouter', 'Firebase', 'REST APIs', 'Git'];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Roshaan ullah'),
              background: Image.network('https://picsum.photos/800/400', fit: BoxFit.cover),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Core Expertise Stack', style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => Card(
                  color: Colors.teal.withOpacity(0.2),
                  child: Center(child: Text(skills[index], style: const TextStyle(fontWeight: FontWeight.bold))),
                ),
                childCount: skills.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 24.0, bottom: 8.0),
              child: Text('Featured Showcases (Tap for Hero)', style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final proj = mockProjects[index];
                return ListTile(
                  leading: Hero(
                    tag: 'avatar-${proj.id}',
                    child: CircleAvatar(backgroundImage: NetworkImage(proj.imageUrl)),
                  ),
                  title: Text(proj.title),
                  subtitle: Text(proj.subtitle),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProjectDetailPage(projectId: proj.id)),
                    );
                  },
                );
              },
              childCount: mockProjects.length,
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectDetailPage extends StatefulWidget {
  final String projectId;
  const ProjectDetailPage({super.key, required this.projectId});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final project = mockProjects.firstWhere((p) => p.id == widget.projectId);

    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'avatar-${project.id}',
            child: Image.network(project.imageUrl, width: double.infinity, height: 250, fit: BoxFit.cover),
          ),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.title, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 6),
                      Text(project.subtitle, style: const TextStyle(color: Colors.teal)),
                      const SizedBox(height: 16),
                      Text(project.description, style: const TextStyle(fontSize: 16, height: 1.5)),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  final _emailFocus = FocusNode();
  final _messageFocus = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    _emailFocus.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Module')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Get In Touch', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocus),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                focusNode: _emailFocus,
                decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_messageFocus),
                validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                focusNode: _messageFocus,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Message Body', border: OutlineInputBorder()),
                textInputAction: TextInputAction.done,
                validator: (value) => (value == null || value.trim().length < 20) ? 'Must be at least 20 characters' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Form Validation Pipeline Success!'), backgroundColor: Colors.green),
                    );
                    _formKey.currentState!.reset();
                  }
                },
                child: const Text('Submit Request'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ProjectsResponsivePage extends StatelessWidget {
  const ProjectsResponsivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Responsive Projects')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.4,
              ),
              itemCount: mockProjects.length,
              itemBuilder: (context, index) => _buildCard(mockProjects[index]),
            );
          } else {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: mockProjects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) => _buildCard(mockProjects[index]),
            );
          }
        },
      ),
    );
  }

  Widget _buildCard(Project project) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Image.network(project.imageUrl, width: double.infinity, fit: BoxFit.cover)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(project.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}

class LoginPage extends StatelessWidget {
  final VoidCallback onLoginSuccess;
  const LoginPage({super.key, required this.onLoginSuccess});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guard Security Login')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('Redirect Guard Active', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                AuthState.login();
                onLoginSuccess();
                Navigator.pop(context);
              },
              child: const Text('Bypass & Authenticate Session'),
            )
          ],
        ),
      ),
    );
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            const Text('Admin Dashboard Secure Access', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                AuthState.logout();
                // Forces a reload by navigating back to home page manually or resetting state
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully!')),
                );
              },
              child: const Text('Logout Session'),
            )
          ],
        ),
      ),
    );
  }
}
