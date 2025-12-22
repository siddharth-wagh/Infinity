# Advisor 360 - Complete Financial Advisory Platform

A comprehensive financial advisory platform consisting of a Flutter mobile application and an automated messaging system for client engagement.

## 🏗️ Project Overview

This project combines a modern Flutter-based financial advisory application with a production-ready FastAPI automation system for client communications. The platform provides comprehensive client management, portfolio tracking, and automated client engagement through WhatsApp and email.

## 📁 Project Structure

```
advisor_360/
├── 📱 Flutter Application (lib/)
├── 🚀 Infinity Automations (infinity-automations/)
├── 📊 Database & Models
├── 🎨 Assets & Resources
└── 📚 Documentation
```

## 🎯 Core Features

### 📱 Flutter Mobile Application

#### **Dashboard & Analytics**
- **Modern Premium UI**: Clean, professional interface with gradient backgrounds and shadows
- **Real-time AUM Tracking**: Live charts showing Assets Under Management growth
- **Client Analytics**: Total clients, AUM, SIP amounts, and performance metrics
- **Interactive Charts**: Custom-painted AUM growth charts with animations
- **Performance Metrics**: Real-time calculation of client performance indicators
- **Risk Assessment**: Identification of clients at risk of removing assets
- **Notification Center**: Centralized client engagement notifications

#### **Client Management**
- **Client Profiles**: Comprehensive client information management
- **Portfolio Tracking**: Net worth history and AUM monitoring
- **Goal Setting**: Financial goal management with target dates
- **Touchpoints**: Client interaction tracking and notes
- **Performance Buckets**: Categorization (doing_well, can_improve, stable)

#### **Broker's Diary System**
- **Daily Schedule**: Date-specific task and reminder management
- **Today's Schedule**: Integrated view of birthdays, reminders, touchpoints, and tasks
- **Client Notifications**: Birthday wishes, encouragement, and congratulations
- **Task Management**: Daily tasks with status tracking
- **Reminder System**: Date-based reminders and notifications

#### **Tools & Calculators**
- **Financial Calculators**: SIP, EMI, and investment planning tools
- **NCA Management**: Net Client Assets tracking and analysis
- **EBU System**: Enhanced Business Unit management
- **Performance Analytics**: Client performance evaluation tools

#### **Settings & Configuration**
- **Profile Management**: Advisor profile with photo upload capability
- **Data Import/Export**: Excel-based client data management
- **Backup & Restore**: Database backup and restoration
- **Theme Customization**: Modern UI with premium color schemes

### 🚀 Infinity Automations (FastAPI System)

#### **Automated Communications**
- **WhatsApp Integration**: Meta Cloud API integration for automated messaging
- **Email Newsletters**: Gmail SMTP for weekly financial insights
- **Template System**: Jinja2-based customizable message templates
- **Scheduled Jobs**: Automated daily birthday messages and weekly newsletters

#### **API Endpoints**
- `POST /send/birthdays` - Automated birthday wishes
- `POST /send/congrats` - Performance congratulations
- `POST /send/encourage` - Encouragement messages
- `POST /newsletter/weekly` - Weekly financial insights

#### **Smart Targeting**
- **Birthday Detection**: Automatic identification of clients with birthdays
- **Performance-based Messaging**: Targeted communications based on client performance
- **Opt-in Management**: Respect for client communication preferences
- **Error Handling**: Comprehensive error handling with retry logic

## 🛠️ Technical Implementation

### **Flutter Application**
- **State Management**: Riverpod with hooks_riverpod for reactive state
- **Navigation**: GoRouter for clean, type-safe routing
- **Database**: SQLite with SQLAlchemy ORM
- **UI Framework**: Custom Material Design with premium styling
- **Charts**: Custom painting for financial data visualization
- **Image Handling**: Camera, gallery, and file system integration

### **FastAPI Automation System**
- **Framework**: FastAPI with async/await support
- **Scheduler**: APScheduler for automated job execution
- **Templates**: Jinja2 for dynamic message generation
- **Database**: SQLite with SQLAlchemy ORM
- **API Integration**: Meta WhatsApp Cloud API, Gmail SMTP
- **Timezone Support**: Asia/Kolkata with configurable timezone

### **Key Technical Achievements**
- **Custom Chart Painting**: Implemented `AumGrowthPainter`, `EnhancedAumGrowthPainter`, and `EnhancedSipsChartPainter`
- **Advanced State Management**: Complex provider relationships for clients, tasks, reminders, and touchpoints
- **Real-time Data Processing**: Live calculation of AUM, SIP totals, and client performance metrics
- **Responsive UI Components**: Custom widgets with hover effects, animations, and premium styling
- **Database Optimization**: Efficient queries with proper indexing and relationship management
- **Error Handling**: Comprehensive error handling with user-friendly feedback
- **Performance Optimization**: Lazy loading, efficient state updates, and memory management

### **Data Models**
```dart
// Core Models
- Client: Comprehensive client information
- NetWorthPoint: AUM tracking over time
- Goal: Financial goal management
- Task: Task and reminder system
- Touchpoint: Client interaction tracking
- NCA/EBU: Performance tracking systems
```

## 🎨 UI/UX Features

### **Design System**
- **Color Palette**: Premium green and creme theme (#2F855A, #F5F5DC, #D4AF37)
- **Typography**: Modern, readable font hierarchy
- **Shadows**: Subtle depth with `Colors.black.withValues(alpha: 0.05)`
- **Gradients**: Professional gradient backgrounds
- **Rounded Corners**: Modern 20px border radius
- **Animations**: Smooth transitions and hover effects

### **Responsive Design**
- **Mobile-First**: Optimized for mobile devices
- **Adaptive Layouts**: Flexible grid and list systems
- **Touch-Friendly**: Large touch targets and intuitive gestures
- **Accessibility**: High contrast and readable text sizes

## 🔧 Development Features

### **Code Quality**
- **Clean Architecture**: Separation of concerns with feature-based organization
- **Type Safety**: Full TypeScript/Dart type safety
- **Error Handling**: Comprehensive error handling and user feedback
- **Logging**: Structured logging for debugging and monitoring
- **Testing**: Unit test framework and test utilities

### **Performance**
- **Lazy Loading**: Efficient data loading and caching
- **Optimized Queries**: Database query optimization
- **Memory Management**: Proper resource cleanup and disposal
- **Background Processing**: Non-blocking operations for smooth UX

## 📊 Database Schema

### **Core Tables**
- **clients**: Client information and preferences
- **net_worth_history**: AUM tracking over time
- **goals**: Financial goal management
- **tasks**: Task and reminder system
- **touchpoints**: Client interaction tracking
- **nca_entries**: Net Client Assets tracking
- **ebu_entries**: Enhanced Business Unit data

### **Relationships**
- One-to-many relationships between clients and related data
- Efficient indexing for performance
- Data integrity constraints
- Soft delete support where appropriate

## 🚀 Getting Started

### **Prerequisites**
- Flutter SDK 3.0+
- Python 3.11+
- SQLite
- Node.js (for some build tools)

### **Flutter App Setup**
```bash
cd advisor_360
flutter pub get
flutter run
```

### **Infinity Automations Setup**
```bash
cd infinity-automations
pip install -r requirements.txt
cp env.example .env
# Edit .env with your credentials
python scripts/seed.py
uvicorn main:app --reload
```

## 📱 Screenshots & Features

### **Dashboard**
- Modern card-based layout
- Real-time metrics display
- Interactive charts and graphs
- Quick action buttons

### **Client Management**
- Clean list views with search
- Detailed client profiles
- Performance indicators
- Touchpoint tracking

### **Broker's Diary**
- Calendar-based interface
- Today's schedule overview
- Client notification system
- Task management tools

### **Tools & Calculators**
- Financial planning calculators
- Performance analytics
- NCA/EBU management
- Export capabilities

## 🔐 Security Features

- **Environment Variables**: Secure credential management
- **Input Validation**: Pydantic models for API validation
- **SQL Injection Protection**: SQLAlchemy ORM usage
- **CORS Configuration**: Proper cross-origin handling
- **Error Sanitization**: Safe error messages

## 📈 Performance Metrics

- **Response Times**: <100ms for most operations
- **Database Queries**: Optimized with proper indexing
- **Memory Usage**: Efficient resource management
- **Scalability**: Designed for growth and expansion

## 🧪 Testing

### **Test Coverage**
- **Unit Tests**: Core functionality testing
- **Integration Tests**: API endpoint testing
- **UI Tests**: Flutter widget testing
- **Database Tests**: Data integrity verification

### **Test Utilities**
- **Mock Data**: Comprehensive test data sets
- **Test Helpers**: Utility functions for testing
- **CI/CD Ready**: Automated testing pipeline support

## 🚀 Deployment

### **Flutter App**
- **Android**: APK and AAB builds
- **iOS**: App Store deployment ready
- **Web**: Progressive Web App support
- **Desktop**: Windows, macOS, Linux support

### **FastAPI System**
- **Docker**: Production-ready containerization
- **Environment Management**: Flexible configuration
- **Health Checks**: Built-in monitoring endpoints
- **Logging**: Structured logging for production

## 📚 Documentation

### **API Documentation**
- **OpenAPI/Swagger**: Auto-generated API docs
- **Endpoint Examples**: Curl commands and responses
- **Error Codes**: Comprehensive error documentation
- **Rate Limits**: API usage guidelines

### **User Guides**
- **Setup Instructions**: Step-by-step installation
- **Feature Documentation**: Detailed feature explanations
- **Troubleshooting**: Common issues and solutions
- **Best Practices**: Usage recommendations

## 🔄 Version History & Development Timeline

### **v1.0.0 - Initial Release**
- Core Flutter application with basic client management
- Dashboard with metrics and basic diary functionality
- SQLite database with basic models

### **v1.1.0 - Enhanced Features & UI Redesign**
- **Premium UI Implementation**: Complete redesign with modern Material Design
- **Color Theme System**: Green & Creme theme (#2F855A, #F5F5DC, #D4AF37)
- **Enhanced Dashboard**: 4-card layout (Total AUM, No. of Clients, Notifications, Clients at Risk)
- **Advanced Analytics**: Real-time AUM tracking with custom charts
- **Touchpoint System**: Client interaction tracking and management
- **Performance Tracking**: Client categorization (doing_well, can_improve, stable)
- **Photo Management**: Profile picture upload for advisors and clients

### **v1.2.0 - Automation System & Advanced Features**
- **FastAPI Backend**: Production-ready automation system
- **WhatsApp Integration**: Meta Cloud API for automated messaging
- **Email Automation**: Gmail SMTP for weekly newsletters
- **Scheduled Jobs**: Daily birthday messages (09:00) and weekly newsletters (Sunday 09:00)
- **Smart Notifications**: Birthday detection, performance-based messaging
- **Template System**: Jinja2 templates for customizable communications
- **Client Engagement**: Automated encouragement and congratulations

### **v1.3.0 - Recent Enhancements**
- **Broker's Diary**: Advanced scheduling with date-specific tasks
- **Today's Schedule**: Integrated view of all daily activities
- **Reminder System**: Date-based reminders and notifications
- **Client Notifications**: Birthday wishes, encouragement, and success celebrations
- **Performance Analytics**: Enhanced client performance tracking
- **Data Import/Export**: Excel-based client management
- **Settings Management**: Comprehensive configuration options

## 🤝 Contributing

### **Development Guidelines**
- **Code Style**: Consistent formatting with black/isort
- **Commit Messages**: Clear, descriptive commit messages
- **Pull Requests**: Comprehensive PR descriptions
- **Testing**: All changes must include tests

### **Feature Requests**
- **Issue Tracking**: GitHub issues for feature requests
- **Enhancement Proposals**: Detailed feature specifications
- **Community Feedback**: User input and suggestions

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **Flutter Team**: For the excellent framework
- **FastAPI Community**: For the robust web framework
- **Financial Advisors**: For domain expertise and feedback
- **Open Source Contributors**: For various libraries and tools

## 📞 Support

### **Getting Help**
- **Documentation**: Comprehensive guides and tutorials
- **Community**: Active development community
- **Issues**: GitHub issues for bug reports
- **Discussions**: Community discussions and Q&A

### **Contact Information**
- **Project Maintainer**: [Your Name]
- **Email**: [your.email@example.com]
- **GitHub**: [Your GitHub Profile]

---

**Advisor 360** - Empowering financial advisors with modern technology and automated client engagement.

*Built with ❤️ using Flutter, FastAPI, and modern web technologies.*
