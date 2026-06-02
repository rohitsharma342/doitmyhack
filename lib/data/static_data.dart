import '../models/contact.dart';
import '../models/task.dart';
import '../models/deal.dart';
import '../models/user.dart';
import '../models/notification.dart';

class StaticData {
  static User currentUser = User(
    id: '1',
    name: 'John Doe',
    email: 'john.doe@doitmyhack.com',
    profileImageUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
    emailNotifications: true,
    pushNotifications: true,
    smsNotifications: false,
  );

  static List<Contact> contacts = [
    Contact(
      id: '1',
      name: 'Sarah Johnson',
      email: 'sarah.johnson@techcorp.com',
      phone: '+1 555-123-4567',
      company: 'TechCorp Inc.',
      notes: 'Interested in enterprise solutions',
      status: 'Active',
      priority: 'High',
      interactions: [
        Interaction(
          id: '1',
          type: 'Email',
          description: 'Sent product brochure',
          date: DateTime.now().subtract(const Duration(days: 2)),
        ),
        Interaction(
          id: '2',
          type: 'Call',
          description: 'Discussed pricing options',
          date: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    Contact(
      id: '2',
      name: 'Michael Chen',
      email: 'mchen@innovate.io',
      phone: '+1 555-234-5678',
      company: 'Innovate.io',
      notes: 'Looking for CRM integration',
      status: 'Active',
      priority: 'Medium',
      interactions: [
        Interaction(
          id: '3',
          type: 'Meeting',
          description: 'Demo presentation',
          date: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Contact(
      id: '3',
      name: 'Emily Davis',
      email: 'emily.d@startupxyz.com',
      phone: '+1 555-345-6789',
      company: 'StartupXYZ',
      notes: 'Early stage startup, budget conscious',
      status: 'Pending',
      priority: 'Low',
      interactions: [],
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    Contact(
      id: '4',
      name: 'Robert Williams',
      email: 'rwilliams@bigenterprise.com',
      phone: '+1 555-456-7890',
      company: 'Big Enterprise LLC',
      notes: 'Enterprise client, needs custom solution',
      status: 'Active',
      priority: 'High',
      interactions: [
        Interaction(
          id: '4',
          type: 'Call',
          description: 'Initial discovery call',
          date: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
    Contact(
      id: '5',
      name: 'Lisa Anderson',
      email: 'lisa@creative.agency',
      phone: '+1 555-567-8901',
      company: 'Creative Agency',
      notes: 'Interested in marketing tools',
      status: 'Inactive',
      priority: 'Medium',
      interactions: [],
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
  ];

  static List<Task> tasks = [
    Task(
      id: '1',
      title: 'Follow up with Sarah Johnson',
      description: 'Send updated pricing proposal',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      status: 'Pending',
      assignedTo: 'John Doe',
      priority: 'High',
    ),
    Task(
      id: '2',
      title: 'Prepare demo for TechCorp',
      description: 'Create customized demo presentation',
      dueDate: DateTime.now().add(const Duration(days: 5)),
      status: 'In Progress',
      assignedTo: 'John Doe',
      priority: 'High',
    ),
    Task(
      id: '3',
      title: 'Send contract to Innovate.io',
      description: 'Finalize and send service agreement',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      status: 'Pending',
      assignedTo: 'John Doe',
      priority: 'Medium',
    ),
    Task(
      id: '4',
      title: 'Quarterly review meeting',
      description: 'Prepare quarterly sales report',
      dueDate: DateTime.now().add(const Duration(days: 7)),
      status: 'Pending',
      assignedTo: 'John Doe',
      priority: 'Low',
    ),
    Task(
      id: '5',
      title: 'Update CRM records',
      description: 'Clean up and update contact information',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Overdue',
      assignedTo: 'John Doe',
      priority: 'Medium',
    ),
  ];

  static List<Deal> deals = [
    Deal(
      id: '1',
      name: 'TechCorp Enterprise Deal',
      contactId: '1',
      contactName: 'Sarah Johnson',
      pipelineStage: 'Negotiation',
      value: 50000.0,
      expectedCloseDate: DateTime.now().add(const Duration(days: 14)),
      notes: 'Large enterprise deal, needs approval from their board',
      priority: 'High',
    ),
    Deal(
      id: '2',
      name: 'Innovate.io Integration',
      contactId: '2',
      contactName: 'Michael Chen',
      pipelineStage: 'Proposal',
      value: 25000.0,
      expectedCloseDate: DateTime.now().add(const Duration(days: 21)),
      notes: 'Integration with existing systems required',
      priority: 'Medium',
    ),
    Deal(
      id: '3',
      name: 'StartupXYZ Starter Package',
      contactId: '3',
      contactName: 'Emily Davis',
      pipelineStage: 'Lead',
      value: 5000.0,
      expectedCloseDate: DateTime.now().add(const Duration(days: 30)),
      notes: 'Startup package with growth options',
      priority: 'Low',
    ),
    Deal(
      id: '4',
      name: 'Big Enterprise Custom Solution',
      contactId: '4',
      contactName: 'Robert Williams',
      pipelineStage: 'Discovery',
      value: 100000.0,
      expectedCloseDate: DateTime.now().add(const Duration(days: 45)),
      notes: 'Custom development required',
      priority: 'High',
    ),
    Deal(
      id: '5',
      name: 'Creative Agency Marketing Suite',
      contactId: '5',
      contactName: 'Lisa Anderson',
      pipelineStage: 'Closed Lost',
      value: 15000.0,
      expectedCloseDate: DateTime.now().subtract(const Duration(days: 10)),
      notes: 'Budget constraints, may revisit next quarter',
      priority: 'Medium',
    ),
  ];

  static List<AppNotification> notifications = [
    AppNotification(
      id: '1',
      title: 'Task Due Tomorrow',
      message: 'Follow up with Sarah Johnson is due tomorrow',
      type: 'task',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    AppNotification(
      id: '2',
      title: 'New Deal Created',
      message: 'TechCorp Enterprise Deal has been created',
      type: 'deal',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
    ),
    AppNotification(
      id: '3',
      title: 'Contact Updated',
      message: 'Michael Chen contact information has been updated',
      type: 'contact',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    AppNotification(
      id: '4',
      title: 'Task Overdue',
      message: 'Update CRM records task is overdue',
      type: 'task',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: false,
    ),
    AppNotification(
      id: '5',
      title: 'Deal Stage Updated',
      message: 'Innovate.io Integration moved to Proposal stage',
      type: 'deal',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  static List<String> teamMembers = [
    'John Doe',
    'Jane Smith',
    'Bob Johnson',
    'Alice Williams',
    'Charlie Brown',
  ];

  static List<String> pipelineStages = [
    'Lead',
    'Discovery',
    'Proposal',
    'Negotiation',
    'Closed Won',
    'Closed Lost',
  ];

  static List<String> taskStatuses = [
    'Pending',
    'In Progress',
    'Completed',
    'Overdue',
    'Cancelled',
  ];

  static List<String> contactStatuses = [
    'Active',
    'Pending',
    'Inactive',
  ];

  static List<String> priorities = [
    'Low',
    'Medium',
    'High',
  ];

  static List<String> interactionTypes = [
    'Email',
    'Call',
    'Meeting',
    'Note',
  ];
}