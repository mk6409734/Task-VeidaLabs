# Learn with Jiji - Web Interface

A beautiful, modern web interface for the Learn with Jiji AI learning companion.

## 🎨 Features

- **Modern UI Design**: Clean, professional interface with smooth animations
- **Real-time Chat**: Interactive conversation with Jiji
- **Resource Display**: Visual cards for learning materials (PPTs, videos, documents)
- **Responsive**: Works on desktop, tablet, and mobile
- **Suggested Queries**: Quick-start questions to get you learning
- **Error Handling**: Clear feedback when backend is unavailable

## 🚀 Quick Start

### Option 1: Open Directly (Simplest)

1. Make sure the backend is running:
   ```bash
   cd learn-with-jiji
   npm run dev
   ```

2. Open `index.html` in your browser:
   - Double-click the file, or
   - Right-click → Open with → Your browser, or
   - Drag and drop into browser window

### Option 2: Using a Local Server

For better CORS handling, use a local server:

```bash
# Using Python
python -m http.server 8080

# Using Node.js (install globally first: npm install -g http-server)
http-server -p 8080

# Using PHP
php -S localhost:8080
```

Then open: `http://localhost:8080`

## 📡 Backend Connection

The web app connects to the backend at `http://localhost:3000/api`

**Important**: Start the backend before using the web app!

```bash
cd learn-with-jiji
npm run dev
```

You should see:
```
🚀 Jiji backend is running on port 3000
📚 Ready to help you learn!
```

## 🎯 How to Use

1. **Ask a Question**: Type your question in the input box and click "Ask Jiji"
2. **Try Suggestions**: Click on any suggested query to get started quickly
3. **View Resources**: Click on resource cards to open learning materials
4. **Keep Learning**: Ask follow-up questions to dive deeper!

## 💡 Sample Questions

- "What is RAG?"
- "Explain Large Language Models"
- "How to write better prompts?"
- "What are vector embeddings?"
- "Tell me about AI safety"

## 🎨 Design Features

### Visual Design
- **Custom Color Palette**: Indigo/pink gradient theme
- **Typography**: Space Mono (code) + Syne (headings)
- **Animations**: Smooth transitions and loading states
- **Dark Theme**: Easy on the eyes for long learning sessions

### UI Components
- **Chat Messages**: Clean bubbles with avatars
- **Resource Cards**: Interactive cards with hover effects
- **Loading States**: Animated dots while Jiji thinks
- **Error Messages**: Clear feedback when something goes wrong

## 🔧 Configuration

### Change Backend URL

Edit line 299 in `index.html`:

```javascript
const API_URL = 'http://localhost:3000/api';  // Change this
```

### Customize Colors

Edit the CSS variables at the top of the `<style>` section:

```css
:root {
    --primary: #6366f1;      /* Main brand color */
    --secondary: #ec4899;    /* Accent color */
    --bg-dark: #0f172a;      /* Background */
    /* ... */
}
```

## 📱 Responsive Design

The interface adapts to different screen sizes:

- **Desktop** (1200px+): Full layout with resource grid
- **Tablet** (768px-1199px): Optimized spacing
- **Mobile** (<768px): Stacked layout, full-width cards

## 🔍 Troubleshooting

### "Failed to connect to server"

**Solution**: Make sure the backend is running on port 3000

```bash
cd learn-with-jiji
npm run dev
```

### CORS Errors in Browser Console

**Solution**: 
1. Ensure backend has CORS enabled (it does by default)
2. Use a local server instead of opening HTML directly
3. Check that API_URL matches your backend address

### Resources Not Loading

**Solution**: 
1. Check browser console for errors
2. Verify backend is connected to Supabase
3. Ensure sample data is in the database

## 🚀 Deployment

### Deploy to Netlify/Vercel

1. Create a new site
2. Upload `index.html`
3. Update `API_URL` to your deployed backend URL
4. Deploy!

### Deploy to GitHub Pages

1. Create a new repository
2. Add `index.html` to root
3. Enable GitHub Pages in settings
4. Update `API_URL` to your backend URL

**Important**: Update the API_URL to point to your deployed backend!

## 🎓 Technical Stack

- **React 18**: UI framework (via CDN)
- **Babel Standalone**: JSX compilation in browser
- **Google Fonts**: Space Mono + Syne typography
- **CSS3**: Custom animations and gradients
- **Fetch API**: Backend communication

## 📦 File Structure

```
learn-with-jiji-web/
└── index.html          # Complete single-file app
    ├── HTML structure
    ├── CSS styling
    └── React components
```

## 🔐 Security Notes

- No sensitive data stored in frontend
- All authentication handled by backend
- CORS properly configured
- Input validation on backend

## 🎉 Features Showcase

### Interactive Chat
- Type naturally or use suggested queries
- Real-time response from Jiji
- Smooth scrolling to new messages

### Resource Cards
- Visual type indicators (PPT, Video, Document)
- Hover animations
- Click to open in new tab

### Empty State
- Welcoming message
- Suggested queries to get started
- Clear call-to-action

### Loading States
- Animated dots while waiting
- Disabled input during loading
- Visual feedback

## 🛠️ Customization Guide

### Add Your Own Questions

Edit the `SAMPLE_QUERIES` array:

```javascript
const SAMPLE_QUERIES = [
    "Your custom question 1",
    "Your custom question 2",
    // ...
];
```

### Change Branding

1. Update logo text (line ~350)
2. Change tagline (line ~351)
3. Modify color scheme (CSS variables)
4. Replace emojis (👤 🤖 💡 etc.)

### Add New Resource Types

1. Add new type to CSS (e.g., `.resource-type.pdf`)
2. Add corresponding emoji in ResourceCard component
3. Update backend to return new type

## 📸 Screenshots

The interface includes:
- Clean chat history view
- Colorful resource cards
- Smooth animations
- Professional dark theme
- Mobile-responsive layout

## 🙏 Credits

- **Design**: Custom modern UI inspired by contemporary web apps
- **Fonts**: Google Fonts (Space Mono, Syne)
- **Icons**: Unicode emojis for simplicity
- **Backend**: Learn with Jiji API

## 📄 License

Part of the Learn with Jiji project for VeidaLabs assignment.

---

**Enjoy learning with Jiji! 🚀**
