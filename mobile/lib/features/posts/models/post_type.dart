/// Post type enum.
/// Represents the subject/category of a post.
library;

enum PostType {
  computerScience('Computer Science'),
  mathematics('Mathematics'),
  physics('Physics'),
  chemistry('Chemistry'),
  biology('Biology'),
  engineering('Engineering'),
  business('Business'),
  psychology('Psychology'),
  history('History'),
  literature('Literature');

  final String value;
  const PostType(this.value);

  static PostType fromString(String value) {
    return PostType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => PostType.computerScience,
    );
  }
}
