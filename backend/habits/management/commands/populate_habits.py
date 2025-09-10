from django.core.management.base import BaseCommand
from habits.models import Habit


class Command(BaseCommand):
    help = 'Populate the database with the 7 Habits of Highly Effective People'

    def handle(self, *args, **options):
        habits_data = [
            {
                "order": 1,
                "name": "Be Proactive",
                "description": "Take responsibility for your life and focus on what you can control. Proactive people take initiative and make things happen rather than waiting for things to happen to them.",
                "icon": "person",
                "color": "#FF6B6B",
                "quote": "I am not a product of my circumstances. I am a product of my decisions.",
                "tips": [
                    "Focus on your Circle of Influence, not your Circle of Concern",
                    "Use proactive language: 'I can', 'I will', 'I choose'",
                    "Take initiative in solving problems",
                    "Make commitments and keep them",
                    "Set goals and work toward them"
                ]
            },
            {
                "order": 2,
                "name": "Begin with the End in Mind",
                "description": "Start with a clear understanding of your destination. Create a personal mission statement and set goals that align with your values and principles.",
                "icon": "target",
                "color": "#4ECDC4",
                "quote": "All things are created twice: first mentally, then physically.",
                "tips": [
                    "Write a personal mission statement",
                    "Visualize your ideal future",
                    "Set SMART goals (Specific, Measurable, Achievable, Relevant, Time-bound)",
                    "Align daily actions with long-term vision",
                    "Regularly review and refine your goals"
                ]
            },
            {
                "order": 3,
                "name": "Put First Things First",
                "description": "Prioritize and execute your most important tasks. Focus on activities that are important but not urgent to prevent fires and create lasting results.",
                "icon": "calendar",
                "color": "#45B7D1",
                "quote": "The key is not to prioritize what's on your schedule, but to schedule your priorities.",
                "tips": [
                    "Use the Eisenhower Matrix to categorize tasks",
                    "Focus on Quadrant 2 activities (Important but Not Urgent)",
                    "Learn to say 'No' to less important activities",
                    "Time block your most important tasks",
                    "Review and plan your week every Sunday"
                ]
            },
            {
                "order": 4,
                "name": "Think Win-Win",
                "description": "Seek mutually beneficial solutions. Look for alternatives that satisfy all parties involved rather than thinking in terms of win-lose or lose-win.",
                "icon": "handshake",
                "color": "#96CEB4",
                "quote": "Win-Win is a frame of mind and heart that constantly seeks mutual benefit.",
                "tips": [
                    "Look for the third alternative in conflicts",
                    "Consider others' perspectives and needs",
                    "Build trust through character and competence",
                    "Negotiate with abundance mentality",
                    "Create agreements that benefit everyone"
                ]
            },
            {
                "order": 5,
                "name": "Seek First to Understand, Then to Be Understood",
                "description": "Listen empathetically before trying to communicate your own ideas. Most people listen with the intent to reply, not to understand.",
                "icon": "ear",
                "color": "#FFEAA7",
                "quote": "Most people do not listen with the intent to understand; they listen with the intent to reply.",
                "tips": [
                    "Practice empathetic listening",
                    "Ask clarifying questions",
                    "Paraphrase what others say to confirm understanding",
                    "Listen to body language and emotions, not just words",
                    "Suspend judgment while listening"
                ]
            },
            {
                "order": 6,
                "name": "Synergize",
                "description": "Combine the strengths of people through positive teamwork. Value differences and work together to create solutions that are better than what anyone could achieve alone.",
                "icon": "users",
                "color": "#DDA0DD",
                "quote": "Synergy is better than my way or your way. It's our way.",
                "tips": [
                    "Value and leverage differences",
                    "Brainstorm creative solutions together",
                    "Build on others' ideas",
                    "Create an environment of trust and openness",
                    "Celebrate diverse perspectives and strengths"
                ]
            },
            {
                "order": 7,
                "name": "Sharpen the Saw",
                "description": "Preserve and enhance your greatest asset - yourself. Regularly renew yourself in four key areas: physical, social/emotional, mental, and spiritual.",
                "icon": "refresh",
                "color": "#FDA7DF",
                "quote": "Give me six hours to chop down a tree and I will spend the first four sharpening the axe.",
                "tips": [
                    "Exercise regularly for physical renewal",
                    "Read and learn for mental renewal",
                    "Build relationships for social/emotional renewal",
                    "Meditate or pray for spiritual renewal",
                    "Take breaks and practice self-care"
                ]
            }
        ]

        created_count = 0
        updated_count = 0

        for habit_data in habits_data:
            habit, created = Habit.objects.get_or_create(
                order=habit_data['order'],
                defaults=habit_data
            )
            
            if created:
                created_count += 1
                self.stdout.write(
                    self.style.SUCCESS(f'Created habit: {habit.name}')
                )
            else:
                # Update existing habit with new data
                for key, value in habit_data.items():
                    setattr(habit, key, value)
                habit.save()
                updated_count += 1
                self.stdout.write(
                    self.style.WARNING(f'Updated habit: {habit.name}')
                )

        self.stdout.write(
            self.style.SUCCESS(
                f'Successfully populated habits: {created_count} created, {updated_count} updated'
            )
        )
