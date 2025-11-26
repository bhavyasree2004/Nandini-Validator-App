#!/usr/bin/env python3
"""
QR Scanner App PowerPoint Generator
Creates a professional PowerPoint presentation for stakeholders
"""

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN
from pptx.dml.color import RGBColor

def create_presentation():
    # Create presentation object
    prs = Presentation()
    
    # Define colors
    blue_color = RGBColor(52, 152, 219)  # #3498db
    dark_color = RGBColor(44, 62, 80)    # #2c3e50
    orange_color = RGBColor(243, 156, 18) # #f39c12
    
    # Slide 1: Title
    slide = prs.slides.add_slide(prs.slide_layouts[0])
    title = slide.shapes.title
    subtitle = slide.placeholders[1]
    
    title.text = "QR Scanner App"
    subtitle.text = "Secure Product Authentication System\n\nProtecting Brands • Ensuring Authenticity • Building Trust"
    
    # Slide 2: Problem Statement
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Current Challenges"
    content.text = """Market Problems We're Solving:

• Counterfeit Products: Fake products damaging brand reputation
• Authentication Difficulty: No easy way to verify product authenticity  
• No Tracking: Cannot monitor product distribution and usage
• Manual Processes: Slow and unreliable verification methods
• Consumer Trust: Customers unsure about product genuineness"""
    
    # Slide 3: Our Solution
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Our Solution"
    content.text = """QR Scanner App - Complete Authentication System

• Generate secure QR codes for products
• Scan & Verify product authenticity instantly
• Track when and where products are scanned
• Prevent counterfeiting with advanced security
• Build consumer confidence and brand trust"""
    
    # Slide 4: Key Features
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Key Features"
    content.text = """For Manufacturers:
• Generate QR codes with product details
• Track scan history and analytics
• Secure encryption prevents duplication
• Easy integration with existing processes

For Consumers:
• Instant product verification
• View complete product information
• Easy-to-use mobile app
• Works on any smartphone"""
    
    # Slide 5: How It Works
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "How It Works"
    content.text = """Simple 3-Step Process:

1. Generate: Manufacturer creates QR code with product details

2. Apply: QR code is printed on product packaging

3. Verify: Consumer scans QR code to verify authenticity"""
    
    # Slide 6: Security Features
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Security Features"
    content.text = """Multi-Layer Protection System:

• Encrypted QR Codes: Cannot be duplicated or forged
• Geographic Validation: Only works in authorized regions
• Time-Based Checks: Validates manufacturing and expiry dates
• Scan Tracking: Monitors usage patterns for anomalies
• Unique Identifiers: Each product has multiple unique IDs"""
    
    # Slide 7: Product Information
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Product Information Captured"
    content.text = """Complete Product Details:

• Manufacturer: Company name and details
• Manufacturing Date: When product was made
• Expiry Date: Product validity period
• Production Facility: Where product was manufactured
• Unique Product ID: Primary and alternate identifiers
• Scan History: When and where scanned"""
    
    # Slide 8: Validation Rules
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Automatic Validation Checks"
    content.text = """System Automatically Verifies:

✓ Product not expired
✓ Valid manufacturing date
✓ Scanned within authorized region
✓ QR code exists in secure database
✓ Location services enabled
✓ Scan attempt limits not exceeded"""
    
    # Slide 9: User Experience
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "User Experience"
    content.text = """Manufacturer App:
• Fill product details in simple form
• Generate QR code instantly
• Share QR code for printing
• View analytics and reports

Consumer App:
• Point camera at QR code
• Get instant verification results
• View complete product information
• Clear success/failure indicators"""
    
    # Slide 10: Technology Benefits
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Technology Benefits"
    content.text = """Cloud-Based & Scalable Solution:

• Universal Access: Works on any smartphone
• Real-time Verification: Instant results
• Secure Cloud Storage: Data protected and backed up
• No Special Hardware: Uses existing devices
• Unlimited Scale: Handles millions of products
• Always Updated: Cloud-based system stays current"""
    
    # Slide 11: Business Impact
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Business Impact"
    content.text = """Immediate & Measurable Benefits:

• Brand Protection: Prevent counterfeit products from damaging reputation
• Consumer Trust: Instant authenticity verification builds confidence
• Market Intelligence: Track product distribution and consumer behavior
• Cost Effective: No expensive hardware or infrastructure required
• ROI: Quick return on investment through brand protection"""
    
    # Slide 12: Implementation
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Implementation Plan"
    content.text = """Quick & Smooth Deployment:

Week 1-2: Deploy mobile applications for Android & iOS
Week 3: Train manufacturer teams on system usage
Week 4: Begin QR code generation and testing
Month 2: Monitor system performance and optimize
Month 3+: Scale across additional regions and products"""
    
    # Slide 13: Success Metrics
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Success Metrics"
    content.text = """Measurable Results & ROI:

• QR Codes Generated: Number of products protected
• Verification Success Rate: System reliability metrics
• Geographic Coverage: Distribution tracking analytics
• Consumer Engagement: App usage and adoption rates
• Counterfeit Detection: Fraud prevention effectiveness
• Brand Trust Score: Consumer confidence improvement"""
    
    # Slide 14: Next Steps
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    title = slide.shapes.title
    content = slide.placeholders[1]
    
    title.text = "Next Steps"
    content.text = """Ready to Launch:

✓ System architecture completed
✓ Mobile applications developed
✓ Cloud infrastructure deployed
✓ Security features implemented
✓ Testing completed successfully

System is ready for immediate deployment!"""
    
    # Slide 15: Thank You
    slide = prs.slides.add_slide(prs.slide_layouts[0])
    title = slide.shapes.title
    subtitle = slide.placeholders[1]
    
    title.text = "Thank You"
    subtitle.text = """Questions & Discussion

Ready for Live Demo

Contact Information:
Development Team
Email: team@qrscanner.app
Phone: +91-XXXX-XXXX"""
    
    # Save presentation
    prs.save('/home/bhavya/Desktop/qr_scanner_app/QR_Scanner_App_Presentation.pptx')
    print("✅ PowerPoint presentation created successfully!")
    print("📁 File saved as: QR_Scanner_App_Presentation.pptx")

if __name__ == "__main__":
    try:
        create_presentation()
    except ImportError:
        print("❌ python-pptx library not found!")
        print("📦 Install it using: pip install python-pptx")
        print("🔄 Then run this script again")
    except Exception as e:
        print(f"❌ Error creating presentation: {e}")